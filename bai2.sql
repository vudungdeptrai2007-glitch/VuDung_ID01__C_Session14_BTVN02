
-- Bối cảnh:
-- Hệ thống quy định rằng:
-- Khi lịch khám đã ở trạng thái 'Completed'
-- thì không được phép chỉnh sửa trạng thái nữa.
-- Tuy nhiên trigger cũ bị sai logic.
-- Lập trình viên kiểm tra NEW.status
-- thay vì OLD.status.
-- Điều này làm hệ thống chặn luôn cả việc
-- cập nhật hợp lệ từ 'Pending' -> 'Completed'.

-- Thử cập nhật lịch khám 104
-- từ Pending sang Completed

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

-- Kết quả:
-- Trigger báo lỗi mặc dù đây là cập nhật hợp lệ.

-- Giải thích:
-- OLD là dữ liệu cũ trước khi UPDATE.
-- NEW là dữ liệu mới sau khi UPDATE.
-- Để kiểm tra xem lịch khám đã hoàn thành trước đó hay chưa
-- thì phải dùng OLD.status.
-- Vì nếu OLD.status = 'Completed'
-- nghĩa là dữ liệu trong database đã khóa rồi
-- và không được phép sửa nữa.


-- Xóa trigger cũ

DROP TRIGGER IF EXISTS PreventStatusRevert;



-- Đổi delimiter để viết trigger

DELIMITER //


-- Tạo lại trigger mới đúng logic

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    -- Kiểm tra trạng thái cũ trong database

    IF OLD.status = 'Completed' THEN

        -- Nếu lịch khám đã completed
        -- thì chặn mọi thao tác UPDATE

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Khong duoc phep cap nhat lich kham da Completed!';

    END IF;

END //


-- Trả delimiter về mặc định

DELIMITER ;


-- GIẢI THÍCH LOGIC MỚI
-- Trigger sẽ chạy trước khi UPDATE.

-- Nếu trạng thái cũ đã là Completed
-- thì hệ thống sẽ khóa bản ghi này.

-- Pending -> Completed  : Được phép
-- Completed -> Cancelled: Bị chặn
-- Completed -> Pending  : Bị chặn
-- Điều này giúp dữ liệu đã chốt sổ
-- không bị thay đổi nữa.