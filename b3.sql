create table Price_Changes_Log (
    log_id int auto_increment primary key,
    medicine_id int,
    old_price decimal(18,2),
    new_price decimal(18,2),
    status varchar(20),
    diff_amount decimal(18,2),
    changed_at datetime default current_timestamp
);

delimiter //

create trigger MedicinePriceControl
before update
on Medicines
for each row
begin

    -- chặn giá không hợp lệ
    if NEW.price <= 0 then
        signal sqlstate '45000'
        set message_text = 'Loi: Gia thuoc moi khong hop le';
    end if;

    -- chỉ xử lý khi giá thay đổi
    if OLD.price <> NEW.price then

        if NEW.price > OLD.price then
            insert into Price_Changes_Log
            (medicine_id, old_price, new_price, status, diff_amount)
            values
            (OLD.medicine_id, OLD.price, NEW.price,
            'TANG GIA', NEW.price - OLD.price);

        elseif NEW.price < OLD.price then
            insert into Price_Changes_Log
            (medicine_id, old_price, new_price, status, diff_amount)
            values
            (OLD.medicine_id, OLD.price, NEW.price,
            'GIAM GIA', OLD.price - NEW.price);

        end if;

    end if;

end //

delimiter ;

-- Test 1: Tăng giá hợp lệ
update Medicines
set price = 20000
where medicine_id = 1;

-- Test 2: Giảm giá hợp lệ
update Medicines
set price = 12000
where medicine_id = 1;

-- Test 3: Cập nhật tồn kho, không đổi giá -> không sinh log
update Medicines
set stock = 300
where medicine_id = 1;

-- Test 4: Giá âm -> bị chặn
update Medicines
set price = -5000
where medicine_id = 1;