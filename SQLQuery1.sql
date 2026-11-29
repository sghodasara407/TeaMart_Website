IF OBJECT_ID('dbo.Reviews', 'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[Reviews] (
        [Id]          INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [UserId]      INT NOT NULL,
        [UserEmail]   NVARCHAR(255) NOT NULL,
        [ProductName] NVARCHAR(MAX) NULL,
        [Rating]      INT NOT NULL,
        [ReviewText]  NVARCHAR(MAX) NULL,
        [Created_at]  DATETIME DEFAULT (GETDATE()) NULL
    );
END