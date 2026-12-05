resource "aws_launch_template" "web" {

  name          = "web-template"
  image_id      = "ami-000d209a4fc9822c4"
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.web.id
  ]

  user_data = base64encode(<<-EOF
#!/bin/bash

dnf update -y

dnf install -y python3 python3-pip postgresql15

pip3 install flask psycopg2-binary

mkdir -p /opt/app

cat <<'PYTHON' > /opt/app/app.py
from flask import Flask
import psycopg2
import time

DB_HOST="${aws_db_instance.postgres.address}"

while True:
    try:
        conn = psycopg2.connect(
            host=DB_HOST,
            database="postgres",
            user="postgres",
            password="Password123!"
        )
        break
    except:
        time.sleep(15)

cur = conn.cursor()

cur.execute("""
CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    quantity INTEGER,
    description TEXT,
    price NUMERIC(10,2)
)
""")

cur.execute("""
INSERT INTO products
(product_name,quantity,description,price)

SELECT *
FROM (
VALUES
('Laptop',10,'Gaming Laptop',4500),
('Phone',25,'Android Phone',1200),
('Monitor',15,'4K Monitor',900),
('Keyboard',50,'Mechanical Keyboard',300),
('Mouse',40,'Gaming Mouse',200),
('Tablet',15,'Android Tablet',1500),
('Printer',5,'Laser Printer',700),
('SSD',30,'1TB SSD',450),
('Webcam',20,'HD Webcam',250),
('Headphones',18,'Wireless Headphones',650)
) AS v(product_name,quantity,description,price)
WHERE NOT EXISTS (
    SELECT 1 FROM products
);
""")

conn.commit()

app = Flask(__name__)

@app.route("/")
def products():

    conn = psycopg2.connect(
        host=DB_HOST,
        database="postgres",
        user="postgres",
        password="Password123!"
    )

    cur = conn.cursor()

    cur.execute("""
    SELECT
      product_name,
      quantity,
      description,
      price
    FROM products
    ORDER BY product_name
    """)

    rows = cur.fetchall()

    html = "<h1>Products Page</h1>"

    html += """
    <table border='1'>
      <tr>
        <th>Product Name</th>
        <th>Quantity</th>
        <th>Description</th>
        <th>Price</th>
      </tr>
    """

    for row in rows:
        html += f"""
        <tr>
          <td>{row[0]}</td>
          <td>{row[1]}</td>
          <td>{row[2]}</td>
          <td>{row[3]}</td>
        </tr>
        """

    html += "</table>"

    return html

app.run(host="0.0.0.0", port=80)
PYTHON

nohup python3 /opt/app/app.py > /var/log/app.log 2>&1 &
EOF
  )

  tag_specifications {

    resource_type = "instance"

    tags = {
      Name = "tt=web"
    }
  }
}