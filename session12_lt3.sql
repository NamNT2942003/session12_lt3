DROP SCHEMA IF EXISTS lt3 CASCADE;
CREATE SCHEMA lt3;
SET search_path TO lt3;
CREATE TABLE products(
                         product_id SERIAL PRIMARY KEY,
                         name VARCHAR(50),
                         stock INT
);
CREATE TABLE sales(
                      sale_id SERIAL PRIMARY KEY,
                      product_id INT REFERENCES products(product_id),
                      quantity INT

);

CREATE FUNCTION before_insert_sales()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS $$
DECLARE v_stock INT;
begin
    SELECT p.stock INTO v_stock FROM products p
    WHERE p.product_id = new.product_id
    ;
    IF new.quantity > v_stock then
        RAISE EXCEPTION 'not enough stock';
    ELSE RETURN NEW;
    end if;

end;
$$;
CREATE TRIGGER trg_before_insert_sales before insert on sales
    for each row
execute function before_insert_sales();

CREATE FUNCTION after_insert_sales()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$

    begin
        UPDATE products
        set stock = stock - new.quantity
        WHERE product_id = new.product_id;
        RETURN new;
        end;
$$;
CREATE TRIGGER trg_after_insert_sale after insert on sales
    for each row
    execute function after_insert_sales();

