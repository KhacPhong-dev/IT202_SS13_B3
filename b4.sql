delimiter //

create trigger tg_insert
before insert on Appointments
for each row
begin
    case
        when exists (
            select 1 from Appointments
            where doctor_id = NEW.doctor_id
            and appointment_date = NEW.appointment_date
            and status <> 'Cancelled'
        )
        then signal sqlstate '45000'
        set message_text = 'Loi: Bac si da co lich hen';
    end case;
end //

create trigger tg_update
before update on Appointments
for each row
begin
    case
        when exists (
            select 1 from Appointments
            where doctor_id = NEW.doctor_id
            and appointment_date = NEW.appointment_date
            and status <> 'Cancelled'
            and appointment_id <> NEW.appointment_id
        )
        then signal sqlstate '45000'
        set message_text = 'Loi: Bac si da co lich hen';
    end case;
end //

delimiter ;

-- test
insert into Appointments values (107,1,101,'2026-06-11 09:00:00','Pending');
insert into Appointments values (108,2,101,'2026-06-10 08:30:00','Pending');
insert into Appointments values (109,2,101,'2026-05-02 10:00:00','Pending');
update Appointments
set status = 'Completed'
where appointment_id = 104;