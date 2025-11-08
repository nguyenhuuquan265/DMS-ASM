
/* 1) Create database and use it */
CREATE DATABASE StudentMarksDB;
GO
USE StudentMarksDB;
GO

/* 2) Create tables with appropriate constraints */
CREATE TABLE dbo.Student
(
    StudentID   INT           NOT NULL PRIMARY KEY,
    [Name]      NVARCHAR(100) NOT NULL,
    Email       VARCHAR(255)  NULL UNIQUE,
    -- Gender: 0 = Male, 1 = Female, NULL = Unknown
    Gender      TINYINT       NULL CHECK (Gender IN (0,1) OR Gender IS NULL)
);
GO

CREATE TABLE dbo.[Subject]
(
    SubjectID INT            NOT NULL PRIMARY KEY,
    sName     NVARCHAR(100)  NOT NULL UNIQUE
);
GO

-- Junction table: one mark per (Student, Subject)
CREATE TABLE dbo.StudentSubject
(
    StudentID INT          NOT NULL,
    SubjectID INT          NOT NULL,
    Mark      INT          NULL CHECK (Mark BETWEEN 0 AND 100),
    [Date]    DATE         NOT NULL CONSTRAINT DF_StudentSubject_Date DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT PK_StudentSubject PRIMARY KEY (StudentID, SubjectID),
    CONSTRAINT FK_StudentSubject_Student FOREIGN KEY (StudentID) REFERENCES dbo.Student(StudentID) ON DELETE CASCADE,
    CONSTRAINT FK_StudentSubject_Subject FOREIGN KEY (SubjectID) REFERENCES dbo.[Subject](SubjectID) ON DELETE CASCADE
);
GO

/* 3) Insert sample data (at least 3 rows each) */
INSERT INTO dbo.Student (StudentID, [Name], Email, Gender) VALUES
(1, N'Nguyễn An', 'an@example.com', 0),
(2, N'Trần Bình',  'binh@example.com', 1),
(3, N'Lê Chi',     NULL, NULL),
(4, N'Phạm Dũng',  'dung@example.com', 0); 

INSERT INTO dbo.[Subject] (SubjectID, sName) VALUES
(10, N'Cơ sở dữ liệu'),
(20, N'Lập trình Java'),
(30, N'Cấu trúc dữ liệu'),
(40, N'Hệ điều hành'); \

INSERT INTO dbo.StudentSubject (StudentID, SubjectID, Mark, [Date]) VALUES
(1, 10, 86, '2024-09-10'),
(2, 10, 58, '2024-09-12'),
(2, 20, 92, '2024-10-01'),
(3, 20, 40, '2024-10-02'),
(4, 30, 77, '2024-10-05');
GO

/* 4) Required queries */

/* 4a) Show all Student Name, Email, Subject Name, Mark which Mark > 5 */
PRINT '--- 4a) Student Name, Email, Subject Name, Mark where Mark > 5 ---';
SELECT s.[Name]       AS StudentName,
       s.Email,
       sub.sName      AS SubjectName,
       ss.Mark
FROM dbo.StudentSubject ss
JOIN dbo.Student s ON s.StudentID = ss.StudentID
JOIN dbo.[Subject] sub ON sub.SubjectID = ss.SubjectID
WHERE ss.Mark > 5;
GO

/* 4b) Show all the subjects in which there is no mark for any students */
PRINT '--- 4b) Subjects with no marks ---';
SELECT sub.SubjectID, sub.sName AS SubjectName
FROM dbo.[Subject] sub
LEFT JOIN dbo.StudentSubject ss ON ss.SubjectID = sub.SubjectID
WHERE ss.SubjectID IS NULL;
GO

/* 4c) Show the list of subject with which, there is at least 2 marks existed */
PRINT '--- 4c) Subjects having at least 2 marks ---';
SELECT sub.SubjectID, sub.sName AS SubjectName, COUNT(*) AS MarkCount
FROM dbo.StudentSubject ss
JOIN dbo.[Subject] sub ON sub.SubjectID = ss.SubjectID
GROUP BY sub.SubjectID, sub.sName
HAVING COUNT(*) >= 2;
GO

/* 5) Create view StudentInfo with gender text (Male/Female/Unknown) */
IF OBJECT_ID(N'dbo.StudentInfo', N'V') IS NOT NULL
    DROP VIEW dbo.StudentInfo;
GO

CREATE VIEW dbo.StudentInfo
AS
SELECT
    s.StudentID,
    ss.SubjectID,
    s.[Name]        AS StudentName,
    s.Email,
    CASE 
        WHEN s.Gender = 0 THEN N'Male'
        WHEN s.Gender = 1 THEN N'Female'
        ELSE N'Unknown'
    END             AS Gender,
    sub.sName       AS SubjectName,
    ss.Mark,
    ss.[Date]
FROM dbo.Student s
LEFT JOIN dbo.StudentSubject ss ON ss.StudentID = s.StudentID
LEFT JOIN dbo.[Subject] sub ON sub.SubjectID = ss.SubjectID;
GO

/* 6) Demo select from the view */
PRINT '--- 5) View: StudentInfo ---';
SELECT * FROM dbo.StudentInfo ORDER BY StudentID, SubjectID;
GO

