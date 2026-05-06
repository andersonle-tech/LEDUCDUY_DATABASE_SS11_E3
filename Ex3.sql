/*
1. Xác định dữ liệu đầu vào và đầu ra
Đầu vào (Input):

Tổng chi phí: Kiểu số (VD: DECIMAL hoặc INT).

Diện bệnh nhân: Kiểu chuỗi ký tự (VD: VARCHAR).

Đầu ra (Output):

Số tiền phải thu: Kiểu số (VD: DECIMAL hoặc INT).

Thông báo trạng thái: Kiểu chuỗi ký tự (VD: VARCHAR).

Đề xuất tham số:

Sử dụng Stored Procedure với các tham số loại IN để truyền dữ liệu đầu vào (Tổng chi phí, Diện bệnh nhân) và tham số loại OUT để hứng dữ liệu trả về (Số tiền phải thu, Thông báo trạng thái).

Đối với trường "Diện bệnh nhân", nên sử dụng kiểu dữ liệu VARCHAR kết hợp đối chiếu logic thay vì ENUM để đảm bảo tính dễ bảo trì và khả năng mở rộng của hệ thống sau này.

2. Giải pháp và các bước thực hiện
Bước 1: Bắt lỗi dữ liệu không hợp lệ. Ngay khi bắt đầu xử lý, kiểm tra xem "Tổng chi phí" có nhỏ hơn 0 hay không. Nếu nhỏ hơn 0, lập tức gán số tiền phải thu bằng 0, xuất thông báo lỗi tương ứng và kết thúc luồng.

Bước 2: Xử lý logic tính toán. Nếu tổng chi phí hợp lệ (>= 0), sử dụng cấu trúc rẽ nhánh (IF...ELSEIF hoặc CASE...WHEN) để đối chiếu "Diện bệnh nhân":

Trường hợp BHYT: Bệnh nhân đóng 20%, tức là Tổng chi phí * 0.2.

Trường hợp VIP: Giảm 10%, tức là Tổng chi phí * 0.9.

Trường hợp THUONG: Đóng 100%, tức là Tổng chi phí * 1.0.

Bước 3: Cập nhật trạng thái. Sau khi tính toán xong số tiền ở Bước 2, gán chuỗi thông báo thành công cho tham số đầu ra.
*/
#Source
DELIMITER //

CREATE PROCEDURE TinhTienVienPhi(
    IN p_TongChiPhi DECIMAL(15,2),
    IN p_DienBenhNhan VARCHAR(20),
    OUT p_SoTienPhaiThu DECIMAL(15,2),
    OUT p_ThongBao VARCHAR(100)
)
BEGIN
    -- Kiểm tra chi phí âm
    IF p_TongChiPhi < 0 THEN
        SET p_SoTienPhaiThu = 0;
        SET p_ThongBao = 'Lỗi: Chi phí không hợp lệ';
    ELSE
        -- Tính toán dựa trên diện bệnh nhân
        IF p_DienBenhNhan = 'BHYT' THEN
            SET p_SoTienPhaiThu = p_TongChiPhi * 0.20;
        ELSEIF p_DienBenhNhan = 'VIP' THEN
            SET p_SoTienPhaiThu = p_TongChiPhi * 0.90;
        ELSEIF p_DienBenhNhan = 'THUONG' THEN
            SET p_SoTienPhaiThu = p_TongChiPhi;
        ELSE
            -- Xử lý dự phòng nếu nhập sai diện bệnh nhân
            SET p_SoTienPhaiThu = p_TongChiPhi; 
        END IF;
        
        -- Cập nhật thông báo thành công
        SET p_ThongBao = 'Đã tính toán xong';
    END IF;
END //

DELIMITER ;
#Kiem Tra
#TH 1
CALL TinhTienVienPhi(1000000, 'BHYT', @tienThu, @trangThai);
SELECT @tienThu AS SoTienCuoiCung, @trangThai AS ThongBao;
#TH 2
CALL TinhTienVienPhi(1000000, 'VIP', @tienThu, @trangThai);
SELECT @tienThu AS SoTienCuoiCung, @trangThai AS ThongBao;
#TH 3
CALL TinhTienVienPhi(1000000, 'THUONG', @tienThu, @trangThai);
SELECT @tienThu AS SoTienCuoiCung, @trangThai AS ThongBao;
#TH 4 
CALL TinhTienVienPhi(-500000, 'BHYT', @tienThu, @trangThai);
SELECT @tienThu AS SoTienCuoiCung, @trangThai AS ThongBao;
