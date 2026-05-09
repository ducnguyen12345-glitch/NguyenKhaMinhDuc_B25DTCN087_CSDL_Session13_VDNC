use RikkeiClinicDB;

/*
Phân tích & Giải pháp
- Đề xuất bảng Price_Changes_Log
Bảng này dùng để lưu lịch sử thay đổi giá thuốc gồm:
mã log
mã thuốc
giá cũ
giá mới
trạng thái tăng/giảm giá
số tiền chênh lệch
thời gian cập nhật

- Trigger dùng: BEFORE UPDATE
- Logic xử lý
Dùng OLD.price để lấy giá cũ
Dùng NEW.price để lấy giá mới

Các trường hợp:
1. Giá mới <= 0
-> Chặn cập nhật: 'Lỗi: Giá thuốc mới không hợp lệ'

2. Giá mới > giá cũ
-> Lưu log: TĂNG GIÁ

3. Giá mới < giá cũ
-> Lưu log: GIẢM GIÁ

4. Giá không đổi
-> Không làm gì, tránh sinh log rác.
*/

-- Triển khai: Viết lệnh tạo bảng Log và tạo Trigger rào chắn theo giải pháp đã đề xuất.
create table Price_Changes_Log(
	log_id int auto_increment primary key,
    medicine_id int not null,
    old_price decimal(18,2),
    new_price decimal(18,2),
    status_change varchar(50),
    price_difference decimal(18,2),
    change_at datetime default current_timestamp,
    foreign key(medicine_id) references Medicines(medicine_id)
); 


Delimiter //

create trigger TrackMedicinePriceChanges
before update on Medicines
for each row

begin

	if(new.price <= 0) then
		signal sqlstate '45000'
        set message_text = 'Lỗi: Giá thuốc mới không hợp lệ';
	end if;


	if(new.price > old.price) then
        insert into Price_Changes_Log(medicine_id, old_price, new_price, status_change, price_difference)
        values(old.medicine_id, old.price, new.price, 'TĂNG GIÁ', new.price - old.price);
	end if;
	
    
	if(new.price < old.price) then
		insert into Price_Changes_Log(medicine_id, old_price, new_price, status_change, price_difference)
        values(old.medicine_id, old.price, new.price, 'GIẢM GIÁ', old.price - new.price);
	end if;

end //

Delimiter ;

select * from Price_Changes_Log;
-- Test tăng giá
update Medicines
set price = 20000
where medicine_id = 1;

-- Test giảm giá
update Medicines
set price = 10000
where medicine_id = 1;

-- Test cập nhật tồn kho (không sinh log)
update Medicines
set stock = 300
where medicine_id = 1;

-- Test giá âm
update Medicines
set price = -5000
where medicine_id = 1;
