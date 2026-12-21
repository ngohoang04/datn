-- MySQL 8.0.16+ / InnoDB. Chạy trong CSDL trống. DATETIME tính theo giờ Hà Nội.
SET NAMES utf8mb4;
CREATE TABLE users (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 full_name VARCHAR(100) NOT NULL, phone VARCHAR(20) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL, role ENUM('CUSTOMER','MANAGER') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE courts (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, name VARCHAR(80) NOT NULL UNIQUE,
 sport VARCHAR(50) NOT NULL, active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE policy (
 id TINYINT PRIMARY KEY, cancel_before_min SMALLINT UNSIGNED NOT NULL,
 advance_days TINYINT UNSIGNED NOT NULL DEFAULT 14,
 hold_min TINYINT UNSIGNED NOT NULL DEFAULT 15,
 cutoff_min TINYINT UNSIGNED NOT NULL DEFAULT 15,
 max_slots TINYINT UNSIGNED NOT NULL DEFAULT 3,
 CHECK(id=1), CHECK(max_slots BETWEEN 1 AND 3)
) ENGINE=InnoDB;

-- Thứ Hai = 1, Chủ nhật = 7. Ngày đóng cửa không có dòng giờ mở.
CREATE TABLE opening_hours (
 court_id INT UNSIGNED NOT NULL, day_no TINYINT UNSIGNED NOT NULL,
 from_hour TINYINT UNSIGNED NOT NULL, to_hour TINYINT UNSIGNED NOT NULL,
 PRIMARY KEY(court_id,day_no), FOREIGN KEY(court_id) REFERENCES courts(id),
 CHECK(day_no BETWEEN 1 AND 7), CHECK(from_hour < to_hour AND to_hour<=24)
) ENGINE=InnoDB;

CREATE TABLE prices (
 court_id INT UNSIGNED NOT NULL, day_no TINYINT UNSIGNED NOT NULL,
 start_hour TINYINT UNSIGNED NOT NULL, amount INT UNSIGNED NOT NULL,
 PRIMARY KEY(court_id,day_no,start_hour),
 FOREIGN KEY(court_id,day_no) REFERENCES opening_hours(court_id,day_no),
 CHECK(start_hour<24)
) ENGINE=InnoDB;

CREATE TABLE bookings (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 court_id INT UNSIGNED NOT NULL, created_by BIGINT UNSIGNED NOT NULL,
 customer_id BIGINT UNSIGNED, contact_name VARCHAR(100), contact_phone VARCHAR(20),
 channel ENUM('WEB','DESK') NOT NULL,
 status ENUM('HELD','CONFIRMED','CANCELLED','EXPIRED','COMPLETED') NOT NULL,
 created_at DATETIME NOT NULL, expires_at DATETIME, confirmed_at DATETIME,
 cancelled_at DATETIME, cancelled_by BIGINT UNSIGNED, cancel_reason VARCHAR(255), completed_at DATETIME,
 UNIQUE(id,court_id), INDEX(customer_id,created_at), INDEX(status,expires_at),
 FOREIGN KEY(court_id) REFERENCES courts(id),
 FOREIGN KEY(created_by) REFERENCES users(id),
 FOREIGN KEY(customer_id) REFERENCES users(id),
 FOREIGN KEY(cancelled_by) REFERENCES users(id),
 CHECK((channel='WEB' AND customer_id IS NOT NULL) OR
 (channel='DESK' AND contact_name IS NOT NULL AND contact_phone IS NOT NULL)),
 CHECK(status<>'HELD' OR expires_at IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Bản ghi lịch sử vẫn còn sau khi trả chỗ. Giá theo từng giờ, đơn vị đồng.
CREATE TABLE booking_items (
 booking_id BIGINT UNSIGNED NOT NULL, starts_at DATETIME NOT NULL,
 court_id INT UNSIGNED NOT NULL, unit_price INT UNSIGNED NOT NULL,
 PRIMARY KEY(booking_id,starts_at), UNIQUE(booking_id,starts_at,court_id),
 FOREIGN KEY(booking_id,court_id) REFERENCES bookings(id,court_id),
 CHECK(MINUTE(starts_at)=0 AND SECOND(starts_at)=0)
) ENGINE=InnoDB;

CREATE TABLE maintenance (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, court_id INT UNSIGNED NOT NULL,
 created_by BIGINT UNSIGNED NOT NULL, starts_at DATETIME NOT NULL, ends_at DATETIME NOT NULL,
 reason VARCHAR(255) NOT NULL, released_at DATETIME, UNIQUE(id,court_id),
 FOREIGN KEY(court_id) REFERENCES courts(id), FOREIGN KEY(created_by) REFERENCES users(id),
 CHECK(starts_at<ends_at AND MINUTE(starts_at)=0 AND SECOND(starts_at)=0 AND MINUTE(ends_at)=0 AND SECOND(ends_at)=0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Mỗi giờ bị chiếm chỉ có một chủ thể, kể cả bảo trì. Không tạo dòng cho giờ trống.
CREATE TABLE occupied_slots (
 court_id INT UNSIGNED NOT NULL, starts_at DATETIME NOT NULL,
 booking_id BIGINT UNSIGNED, maintenance_id BIGINT UNSIGNED,
 PRIMARY KEY(court_id,starts_at),
 FOREIGN KEY(booking_id,starts_at,court_id) REFERENCES booking_items(booking_id,starts_at,court_id),
 FOREIGN KEY(maintenance_id,court_id) REFERENCES maintenance(id,court_id),
 CHECK((booking_id IS NULL) <> (maintenance_id IS NULL)),
 CHECK(MINUTE(starts_at)=0 AND SECOND(starts_at)=0)
) ENGINE=InnoDB;

CREATE TABLE payments (
 booking_id BIGINT UNSIGNED PRIMARY KEY, amount INT UNSIGNED NOT NULL, paid_at DATETIME NOT NULL,
 FOREIGN KEY(booking_id) REFERENCES bookings(id), INDEX(paid_at)
) ENGINE=InnoDB;

CREATE TABLE payment_log (
 id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, booking_id BIGINT UNSIGNED NOT NULL,
 actor_id BIGINT UNSIGNED NOT NULL, changed_at DATETIME NOT NULL, old_amount INT UNSIGNED,
 new_amount INT UNSIGNED NOT NULL, reason VARCHAR(255) NOT NULL,
 FOREIGN KEY(booking_id) REFERENCES payments(booking_id), FOREIGN KEY(actor_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE request_keys (
 actor_id BIGINT UNSIGNED NOT NULL, request_key VARCHAR(100) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 payload_digest CHAR(64) NOT NULL, booking_id BIGINT UNSIGNED, response_code SMALLINT UNSIGNED,
 response_body JSON, created_at DATETIME NOT NULL,
 PRIMARY KEY(actor_id,request_key), FOREIGN KEY(actor_id) REFERENCES users(id),
 FOREIGN KEY(booking_id) REFERENCES bookings(id)
) ENGINE=InnoDB;
