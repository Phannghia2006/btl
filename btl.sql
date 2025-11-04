-- ============================================
-- QUẢN LÝ HỌC VIỆN - FULL SCRIPT (~400 dòng)
-- Database: QuanLyHocVien
-- Chạy trên: SQL Server (SSMS)
-- ============================================

IF DB_ID('QuanLyHocVien') IS NOT NULL
BEGIN
    ALTER DATABASE QuanLyHocVien SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuanLyHocVien;
END
GO

CREATE DATABASE QuanLyHocVien;
GO

USE QuanLyHocVien;
GO

-- ========== TABLES ==========
CREATE TABLE Department(
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DeptCode NVARCHAR(10) NOT NULL UNIQUE,
    DeptName NVARCHAR(150) NOT NULL,
    Office NVARCHAR(100) NULL
);
GO

CREATE TABLE Room(
    RoomID INT IDENTITY(1,1) PRIMARY KEY,
    RoomCode NVARCHAR(20) NOT NULL UNIQUE,
    Capacity INT NOT NULL CHECK(Capacity>=0),
    Location NVARCHAR(200) NULL
);
GO

CREATE TABLE Instructor(
    InstructorID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeCode NVARCHAR(12) NOT NULL UNIQUE,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) UNIQUE NULL,
    HireDate DATE NOT NULL DEFAULT GETDATE(),
    DepartmentID INT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_Instructor_Department FOREIGN KEY(DepartmentID) REFERENCES Department(DepartmentID) ON DELETE SET NULL
);
GO

CREATE TABLE Course(
    CourseID CHAR(6) PRIMARY KEY,
    CourseCode NVARCHAR(12) NOT NULL UNIQUE,
    Title NVARCHAR(250) NOT NULL,
    Credits INT NOT NULL CHECK(Credits BETWEEN 1 AND 10),
    DepartmentID INT NULL,
    CONSTRAINT FK_Course_Department FOREIGN KEY(DepartmentID) REFERENCES Department(DepartmentID) ON DELETE SET NULL
);
GO

CREATE TABLE Student(
    StudentID INT IDENTITY(1000,1) PRIMARY KEY,
    StudentCode NVARCHAR(12) NOT NULL UNIQUE,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    DOB DATE NULL,
    Email NVARCHAR(100) UNIQUE NULL,
    RegisteredDate DATE NOT NULL DEFAULT GETDATE(),
    IsActive BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE ClassOffering(
    ClassID INT IDENTITY(1,1) PRIMARY KEY,
    ClassCode NVARCHAR(20) NOT NULL UNIQUE,
    CourseID CHAR(6) NOT NULL,
    Term NVARCHAR(20) NOT NULL,
    Year INT NOT NULL,
    InstructorID INT NULL,
    RoomID INT NULL,
    Capacity INT NOT NULL CHECK(Capacity>=0),
    StartDate DATE NULL,
    EndDate DATE NULL,
    Status NVARCHAR(20) NOT NULL DEFAULT 'Planned' CHECK(Status IN ('Planned','Open','Closed','Cancelled')),
    CONSTRAINT FK_Class_Course FOREIGN KEY(CourseID) REFERENCES Course(CourseID) ON DELETE CASCADE,
    CONSTRAINT FK_Class_Instructor FOREIGN KEY(InstructorID) REFERENCES Instructor(InstructorID) ON DELETE SET NULL,
    CONSTRAINT FK_Class_Room FOREIGN KEY(RoomID) REFERENCES Room(RoomID) ON DELETE SET NULL
);
GO

CREATE TABLE Enrollment(
    EnrollmentID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    ClassID INT NOT NULL,
    EnrollDate DATETIME NOT NULL DEFAULT GETDATE(),
    Status NVARCHAR(20) NOT NULL DEFAULT 'Enrolled' CHECK(Status IN ('Enrolled','Dropped','Completed')),
    FinalGrade DECIMAL(4,2) NULL CHECK(FinalGrade>=0 AND FinalGrade<=10),
    CONSTRAINT UQ_Enrollment_Student_Class UNIQUE(StudentID,ClassID),
    CONSTRAINT FK_Enrollment_Student FOREIGN KEY(StudentID) REFERENCES Student(StudentID) ON DELETE CASCADE,
    CONSTRAINT FK_Enrollment_Class FOREIGN KEY(ClassID) REFERENCES ClassOffering(ClassID) ON DELETE CASCADE
);
GO

CREATE TABLE Schedule(
    ScheduleID INT IDENTITY(1,1) PRIMARY KEY,
    ClassID INT NOT NULL,
    DayOfWeek TINYINT NOT NULL CHECK(DayOfWeek BETWEEN 1 AND 7),
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    CONSTRAINT FK_Schedule_Class FOREIGN KEY(ClassID) REFERENCES ClassOffering(ClassID) ON DELETE CASCADE,
    CONSTRAINT CHK_Time_Order CHECK(EndTime>StartTime)
);
GO

CREATE TABLE Attendance(
    AttendanceID INT IDENTITY(1,1) PRIMARY KEY,
    ClassID INT NOT NULL,
    AttendanceDate DATE NOT NULL,
    StudentID INT NOT NULL,
    Status NVARCHAR(20) NOT NULL CHECK(Status IN ('Present','Absent','Late','Excused')),
    Note NVARCHAR(250) NULL,
    CONSTRAINT FK_Attendance_Class FOREIGN KEY(ClassID) REFERENCES ClassOffering(ClassID) ON DELETE CASCADE,
    CONSTRAINT FK_Attendance_Student FOREIGN KEY(StudentID) REFERENCES Student(StudentID) ON DELETE CASCADE,
    CONSTRAINT UQ_Attendance_Class_Student_Date UNIQUE(ClassID,StudentID,AttendanceDate)
);
GO

CREATE TABLE Payment(
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT NOT NULL,
    ClassID INT NULL,
    Amount DECIMAL(12,2) NOT NULL CHECK(Amount>=0),
    PaymentDate DATETIME NOT NULL DEFAULT GETDATE(),
    Method NVARCHAR(50) NULL,
    Note NVARCHAR(250) NULL,
    CONSTRAINT FK_Payment_Student FOREIGN KEY(StudentID) REFERENCES Student(StudentID) ON DELETE CASCADE,
    CONSTRAINT FK_Payment_Class FOREIGN KEY(ClassID) REFERENCES ClassOffering(ClassID) ON DELETE SET NULL
);
GO

-- ========== SAMPLE DATA ==========
INSERT INTO Department(DeptCode,DeptName,Office) VALUES
('IT','Công nghệ thông tin','Tòa A - P101'),
('BM','Quản trị kinh doanh','Tòa B - P201'),
('EN','Ngoại ngữ','Tòa C - P301');
GO

INSERT INTO Room(RoomCode,Capacity,Location) VALUES
('A101',40,'Tòa A - Tầng 1'),
('A102',30,'Tòa A - Tầng 1'),
('B201',35,'Tòa B - Tầng 2'),
('C301',50,'Tòa C - Tầng 3');
GO

INSERT INTO Instructor(EmployeeCode,FirstName,LastName,Email,DepartmentID) VALUES
('GV0001','Phan','Nghia','ngia.phan@hocvien.edu',1),
('GV0002','Nguyen','Anh','anh.nguyen@hocvien.edu',1),
('GV0003','Nguyen','Cong','cong.nguyen@hocvien.edu',2),
('GV0004','Dong','Hoang','hoang.dong@hocvien.edu',3),
('GV0005','Hoang','Minh','minh.hoang@hocvien.edu',1),
('GV0006','Ngoc','Han','han.ngoc@hocvien.edu',2);
GO

INSERT INTO Course(CourseID,CourseCode,Title,Credits,DepartmentID) VALUES
('CS101','CS-101','Lập trình cơ bản',3,1),
('CS201','CS-201','Cấu trúc dữ liệu',4,1),
('DB101','DB-101','Cơ sở dữ liệu',3,1),
('OS101','OS-101','Hệ điều hành',3,1),
('BA101','BA-101','Nguyên lý quản trị',3,2),
('MK101','MK-101','Marketing căn bản',3,2),
('EN101','EN-101','Tiếng Anh cơ bản',2,3),
('EN201','EN-201','Tiếng Anh nâng cao',3,3),
('AI101','AI-101','Giới thiệu AI',3,1),
('WD101','WD-101','Phát triển web',3,1);
GO

-- Insert ~40 students (bulk)
INSERT INTO Student(StudentCode,FirstName,LastName,DOB,Email) VALUES
('SV1001','Pham','Quoc','2003-03-10','quoc.pham@student.edu'),
('SV1002','Ho','Mai','2002-11-20','mai.ho@student.edu'),
('SV1003','Bui','Linh','2003-07-05','linh.bui@student.edu'),
('SV1004','Nguyen','Long','2002-01-15','long.nguyen@student.edu'),
('SV1005','Le','Hoa','2003-06-22','hoa.le@student.edu'),
('SV1006','Tran','Khanh','2003-04-11','khanh.tran@student.edu'),
('SV1007','Vo','Minh','2002-09-02','minh.vo@student.edu'),
('SV1008','Do','An','2003-12-30','an.do@student.edu'),
('SV1009','Pham','Huy','2003-05-18','huy.pham@student.edu'),
('SV1010','Nguyen','Hanh','2002-08-08','hanh.nguyen@student.edu'),
('SV1011','Le','Nam','2003-02-27','nam.le@student.edu'),
('SV1012','Ho','Lan','2003-10-10','lan.ho@student.edu'),
('SV1013','Bui','Tuan','2002-06-06','tuan.bui@student.edu'),
('SV1014','Nguyen','Vy','2003-01-01','vy.nguyen@student.edu'),
('SV1015','Pham','An','2003-07-20','an.pham@student.edu'),
('SV1016','Le','Minh','2002-12-12','minh.le@student.edu'),
('SV1017','Tran','Hoa','2003-09-09','hoa.tran@student.edu'),
('SV1018','Nguyen','Thu','2003-11-11','thu.nguyen@student.edu'),
('SV1019','Pham','Duc','2002-03-03','duc.pham@student.edu'),
('SV1020','Le','Phuong','2003-04-04','phuong.le@student.edu'),
('SV1021','Ho','Quyen','2003-05-05','quyen.ho@student.edu'),
('SV1022','Bui','An','2003-06-06','an2.bui@student.edu'),
('SV1023','Nguyen','Tuan','2002-07-07','tuan.nguyen@student.edu'),
('SV1024','Tran','Ly','2003-08-08','ly.tran@student.edu'),
('SV1025','Le','Quynh','2003-09-09','quynh.le@student.edu'),
('SV1026','Pham','Phat','2002-10-10','phat.pham@student.edu'),
('SV1027','Ngoc','Anh','2003-11-11','anh.ngoc@student.edu'),
('SV1028','Hoang','Ha','2002-02-02','ha.hoang@student.edu'),
('SV1029','Do','Hung','2003-03-03','hung.do@student.edu'),
('SV1030','Bach','Khoa','2003-04-04','khoa.bach@student.edu'),
('SV1031','Luong','Minh','2002-05-05','minh.luong@student.edu'),
('SV1032','Trinh','Mai','2003-06-06','mai.trinh@student.edu'),
('SV1033','Nguyen','Anh','2003-07-07','anh.nguyen2@student.edu'),
('SV1034','Pham','Linh','2002-08-08','linh.pham2@student.edu'),
('SV1035','Le','Hai','2003-09-09','hai.le@student.edu'),
('SV1036','Tran','Duc','2002-10-10','duc.tran@student.edu'),
('SV1037','Nguyen','Minh','2003-11-11','minh.nguyen2@student.edu'),
('SV1038','Ho','Bao','2002-12-12','bao.ho@student.edu'),
('SV1039','Bui','Hieu','2003-01-13','hieu.bui@student.edu'),
('SV1040','Pham','Quynh','2003-02-14','quynh.pham2@student.edu');
GO

-- Create ClassOfferings (~10 classes)
INSERT INTO ClassOffering(ClassCode,CourseID,Term,Year,InstructorID,RoomID,Capacity,StartDate,EndDate,Status) VALUES
('CS101-SP25-01','CS101','2025Spring',2025,1,1,40,'2025-02-15','2025-05-15','Open'),
('CS201-SP25-01','CS201','2025Spring',2025,2,2,35,'2025-02-15','2025-05-15','Open'),
('DB101-SP25-01','DB101','2025Spring',2025,1,1,35,'2025-02-16','2025-05-16','Open'),
('OS101-SP25-01','OS101','2025Spring',2025,5,2,30,'2025-02-16','2025-05-16','Open'),
('BA101-SP25-01','BA101','2025Spring',2025,3,3,30,'2025-02-17','2025-05-17','Open'),
('MK101-SP25-01','MK101','2025Spring',2025,3,3,30,'2025-02-17','2025-05-17','Open'),
('EN101-SP25-01','EN101','2025Spring',2025,4,4,50,'2025-02-18','2025-05-18','Open'),
('EN201-SP25-01','EN201','2025Spring',2025,4,4,50,'2025-02-18','2025-05-18','Open'),
('AI101-SP25-01','AI101','2025Spring',2025,1,1,30,'2025-02-19','2025-05-19','Open'),
('WD101-SP25-01','WD101','2025Spring',2025,5,2,35,'2025-02-19','2025-05-19','Open');
GO

-- Enroll a number of students across classes
INSERT INTO Enrollment(StudentID,ClassID) VALUES
(1000,1),(1001,1),(1002,1),(1003,1),(1004,1),(1005,2),(1006,2),(1007,2),
(1008,3),(1009,3),(1010,3),(1011,4),(1012,4),(1013,5),(1014,5),(1015,6),
(1016,6),(1017,7),(1018,7),(1019,7),(1020,8),(1021,8),(1022,9),(1023,9),
(1024,10),(1025,10),(1026,1),(1027,2),(1028,3),(1029,4),(1030,5);
GO

-- Schedules for classes
INSERT INTO Schedule(ClassID,DayOfWeek,StartTime,EndTime) VALUES
(1,1,'08:00','10:00'),(1,3,'08:00','10:00'),
(2,2,'10:00','12:00'),(2,4,'10:00','12:00'),
(3,1,'13:00','15:00'),(4,2,'13:00','15:00'),
(5,3,'15:00','17:00'),(6,4,'15:00','17:00'),
(7,5,'08:00','10:00'),(8,2,'08:00','10:00'),
(9,3,'10:00','12:00'),(10,4,'10:00','12:00');
GO

-- Sample payments
INSERT INTO Payment(StudentID,ClassID,Amount,Method) VALUES
(1000,1,1500000,'Cash'),(1001,1,1500000,'Card'),(1002,1,1500000,'Transfer'),
(1003,2,1400000,'Card'),(1004,3,1300000,'Cash');
GO

-- Attendance sample
INSERT INTO Attendance(ClassID,AttendanceDate,StudentID,Status) VALUES
(1,'2025-02-16',1000,'Present'),
(1,'2025-02-16',1001,'Absent'),
(1,'2025-02-16',1002,'Present'),
(2,'2025-02-17',1005,'Present');
GO

-- ========== FUNCTIONS ==========
CREATE FUNCTION fn_StudentFullName(@StudentID INT) RETURNS NVARCHAR(200) AS
BEGIN
    DECLARE @name NVARCHAR(200);
    SELECT @name = CONCAT(FirstName,' ',LastName) FROM Student WHERE StudentID=@StudentID;
    RETURN ISNULL(@name,'Unknown');
END;
GO

CREATE FUNCTION fn_ClassFillPercent(@ClassID INT) RETURNS DECIMAL(5,2) AS
BEGIN
    DECLARE @cap INT = (SELECT Capacity FROM ClassOffering WHERE ClassID=@ClassID);
    DECLARE @enrolled INT = (SELECT COUNT(*) FROM Enrollment WHERE ClassID=@ClassID AND Status='Enrolled');
    IF @cap IS NULL OR @cap = 0 RETURN 0;
    RETURN ROUND(CAST(@enrolled * 100.0 / @cap AS DECIMAL(5,2)),2);
END;
GO

CREATE FUNCTION fn_GetAverageGrade(@StudentID INT) RETURNS DECIMAL(4,2) AS
BEGIN
    DECLARE @avg DECIMAL(4,2);
    SELECT @avg = AVG(FinalGrade) FROM Enrollment WHERE StudentID=@StudentID AND FinalGrade IS NOT NULL;
    RETURN ISNULL(@avg,0);
END;
GO

-- ========== STORED PROCEDURES ==========
CREATE PROCEDURE sp_EnrollStudent @StudentID INT, @ClassID INT, @ResultMessage NVARCHAR(250) OUTPUT AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS(SELECT 1 FROM Student WHERE StudentID=@StudentID AND IsActive=1)
    BEGIN SET @ResultMessage='Sinh viên không tồn tại hoặc bị khoá.'; RETURN; END
    IF NOT EXISTS(SELECT 1 FROM ClassOffering WHERE ClassID=@ClassID AND Status='Open')
    BEGIN SET @ResultMessage='Lớp không tồn tại hoặc chưa mở.'; RETURN; END
    IF EXISTS(SELECT 1 FROM Enrollment WHERE StudentID=@StudentID AND ClassID=@ClassID)
    BEGIN SET @ResultMessage='Sinh viên đã đăng ký.'; RETURN; END
    DECLARE @Capacity INT = (SELECT Capacity FROM ClassOffering WHERE ClassID=@ClassID);
    DECLARE @Current INT = (SELECT COUNT(*) FROM Enrollment WHERE ClassID=@ClassID AND Status='Enrolled');
    IF @Capacity IS NOT NULL AND @Current >= @Capacity BEGIN SET @ResultMessage='Lớp đã đầy.'; RETURN; END
    INSERT INTO Enrollment(StudentID,ClassID) VALUES(@StudentID,@ClassID);
    SET @ResultMessage='Ghi danh thành công.';
END;
GO

CREATE PROCEDURE sp_UpdateFinalGrade @EnrollmentID INT, @Grade DECIMAL(4,2), @ResultMessage NVARCHAR(250) OUTPUT AS
BEGIN
    SET NOCOUNT ON;
    IF @Grade IS NULL OR @Grade<0 OR @Grade>10 BEGIN SET @ResultMessage='Điểm không hợp lệ.'; RETURN; END
    IF NOT EXISTS(SELECT 1 FROM Enrollment WHERE EnrollmentID=@EnrollmentID) BEGIN SET @ResultMessage='Không tìm thấy ghi danh.'; RETURN; END
    UPDATE Enrollment SET FinalGrade=@Grade, Status='Completed' WHERE EnrollmentID=@EnrollmentID;
    SET @ResultMessage='Cập nhật điểm thành công.';
END;
GO

CREATE PROCEDURE sp_CreateClass @ClassCode NVARCHAR(20),@CourseID CHAR(6),@Term NVARCHAR(20),@Year INT,
    @InstructorID INT=NULL,@RoomID INT=NULL,@Capacity INT=30,@StartDate DATE=NULL,@EndDate DATE=NULL,@Result NVARCHAR(250) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS(SELECT 1 FROM Course WHERE CourseID=@CourseID) BEGIN SET @Result='Course không tồn tại.'; RETURN; END
    INSERT INTO ClassOffering(ClassCode,CourseID,Term,Year,InstructorID,RoomID,Capacity,StartDate,EndDate,Status)
    VALUES(@ClassCode,@CourseID,@Term,@Year,@InstructorID,@RoomID,@Capacity,@StartDate,@EndDate,'Planned');
    SET @Result='Tạo lớp học thành công.';
END;
GO

CREATE PROCEDURE sp_SearchStudent @Keyword NVARCHAR(100) AS
BEGIN
    SELECT StudentID,StudentCode,FirstName,LastName,Email FROM Student
    WHERE StudentCode LIKE '%'+@Keyword+'%' OR FirstName LIKE '%'+@Keyword+'%' OR LastName LIKE '%'+@Keyword+'%';
END;
GO

CREATE PROCEDURE sp_CourseStatistic @CourseID CHAR(6) AS
BEGIN
    SELECT c.CourseID,c.Title, COUNT(e.EnrollmentID) AS Enrolled, AVG(e.FinalGrade) AS AvgGrade
    FROM Course c
    LEFT JOIN ClassOffering cl ON cl.CourseID=c.CourseID
    LEFT JOIN Enrollment e ON e.ClassID=cl.ClassID AND e.Status='Completed'
    WHERE c.CourseID=@CourseID
    GROUP BY c.CourseID,c.Title;
END;
GO

-- ========== TRIGGERS ==========
-- Prevent over capacity on insert into Enrollment
CREATE TRIGGER trg_PreventOverCapacity ON Enrollment AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN ClassOffering cl ON i.ClassID = cl.ClassID
        GROUP BY i.ClassID, cl.Capacity
        HAVING COUNT(*) > MAX(cl.Capacity)
    )
    BEGIN
        RAISERROR('Lớp đã đầy, hủy ghi danh.',16,1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- After updating FinalGrade, optionally do something (example: log)
CREATE TRIGGER trg_AfterGradeUpdate ON Enrollment AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(FinalGrade)
    BEGIN
        -- Simple example: ensure Status becomes Completed when FinalGrade is set
        UPDATE Enrollment SET Status='Completed' WHERE FinalGrade IS NOT NULL AND Status <> 'Completed';
    END
END;
GO

-- ========== VIEWS ==========
CREATE VIEW vw_StudentTranscript AS
SELECT s.StudentID,s.StudentCode, CONCAT(s.FirstName,' ',s.LastName) AS StudentName,
       co.CourseID, co.Title, cl.ClassCode, cl.Term, cl.Year, e.FinalGrade
FROM Student s
JOIN Enrollment e ON s.StudentID = e.StudentID
JOIN ClassOffering cl ON e.ClassID = cl.ClassID
JOIN Course co ON cl.CourseID = co.CourseID;
GO

CREATE VIEW vw_ClassEnrollmentCount AS
SELECT cl.ClassID, cl.ClassCode, cl.CourseID, co.Title, cl.Term, cl.Year, cl.Capacity,
       COUNT(e.EnrollmentID) AS EnrolledCount
FROM ClassOffering cl
LEFT JOIN Enrollment e ON cl.ClassID = e.ClassID AND e.Status='Enrolled'
LEFT JOIN Course co ON cl.CourseID = co.CourseID
GROUP BY cl.ClassID, cl.ClassCode, cl.CourseID, co.Title, cl.Term, cl.Year, cl.Capacity;
GO

CREATE VIEW vw_CourseRevenue AS
SELECT c.CourseID, c.CourseCode, c.Title, SUM(p.Amount) AS TotalRevenue
FROM Course c
LEFT JOIN ClassOffering cl ON cl.CourseID = c.CourseID
LEFT JOIN Payment p ON p.ClassID = cl.ClassID
GROUP BY c.CourseID, c.CourseCode, c.Title;
GO

CREATE VIEW vw_StudentAvgGrade AS
SELECT s.StudentID, s.StudentCode, CONCAT(s.FirstName,' ',s.LastName) AS StudentName,
       AVG(e.FinalGrade) AS AvgGrade, COUNT(e.EnrollmentID) AS CoursesTaken
FROM Student s
LEFT JOIN Enrollment e ON s.StudentID = e.StudentID AND e.FinalGrade IS NOT NULL
GROUP BY s.StudentID, s.StudentCode, CONCAT(s.FirstName,' ',s.LastName);
GO

-- Additional helper views
CREATE VIEW vw_StudentByDept AS
SELECT d.DeptName, s.StudentID, s.StudentCode, CONCAT(s.FirstName,' ',s.LastName) AS StudentName
FROM Student s
LEFT JOIN Enrollment e ON s.StudentID = e.StudentID
LEFT JOIN ClassOffering cl ON e.ClassID = cl.ClassID
LEFT JOIN Course c ON cl.CourseID = c.CourseID
LEFT JOIN Department d ON c.DepartmentID = d.DepartmentID;
GO

CREATE VIEW vw_CourseSummary AS
SELECT c.CourseID, c.Title, COUNT(DISTINCT cl.ClassID) AS NumClasses, SUM(ISNULL(p.Amount,0)) AS Revenue
FROM Course c
LEFT JOIN ClassOffering cl ON cl.CourseID = c.CourseID
LEFT JOIN Payment p ON p.ClassID = cl.ClassID
GROUP BY c.CourseID, c.Title;
GO

-- ========== INDEXES ==========
CREATE INDEX IX_Enrollment_StudentID ON Enrollment(StudentID);
CREATE INDEX IX_Enrollment_ClassID ON Enrollment(ClassID);
CREATE INDEX IX_ClassOffering_CourseID ON ClassOffering(CourseID);
GO

-- ========== SAMPLE QUERIES for testing ==========
-- 1) All students
SELECT TOP 50 StudentID, StudentCode, FirstName+' '+LastName AS FullName, Email FROM Student;
GO

-- 2) Class occupancy
SELECT ClassID, ClassCode, dbo.fn_ClassFillPercent(ClassID) AS FillPercent FROM ClassOffering;
GO

-- 3) Transcript sample
SELECT * FROM vw_StudentTranscript WHERE StudentID BETWEEN 1000 AND 1010;
GO

-- 4) Course revenue
SELECT * FROM vw_CourseRevenue ORDER BY TotalRevenue DESC;
GO

-- 5) Top students by average grade (Completed only)
SELECT TOP 10 s.StudentID, CONCAT(s.FirstName,' ',s.LastName) AS Name, dbo.fn_GetAverageGrade(s.StudentID) AS AvgGrade
FROM Student s
ORDER BY AvgGrade DESC;
GO

PRINT 'QuanLyHocVien database created successfully.';
