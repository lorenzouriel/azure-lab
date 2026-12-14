-- Semi-annual employee performance reviews.
CREATE TABLE [human_resources].[performance_reviews]
(
    [id]            INT IDENTITY(1,1) NOT NULL, -- 4 bytes
    [public_id]     UNIQUEIDENTIFIER  NOT NULL  -- 16 bytes
        CONSTRAINT [DF_performance_reviews_public_id] DEFAULT NEWID(),
    [employee_id]   INT               NOT NULL, -- 4 bytes
    [reviewer_id]   INT               NOT NULL, -- 4 bytes
    [period]        CHAR(7)           NOT NULL, -- 7 bytes
    [score]         DECIMAL(3, 2)     NOT NULL, -- 5 bytes
    [rating]        VARCHAR(20)       NOT NULL, -- ~18 bytes avg (20 bytes max)
    [comments]      NVARCHAR(80)      NOT NULL, -- ~76 bytes avg (160 bytes max)
    [reviewed_on]   DATE              NOT NULL, -- 3 bytes
    [status]        TINYINT           NOT NULL  -- 1 byte
        CONSTRAINT [DF_performance_reviews_status] DEFAULT 1,
    [created_at]    DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_performance_reviews_created_at] DEFAULT SYSUTCDATETIME(),
    [updated_at]    DATETIME2(3)      NOT NULL  -- 7 bytes
        CONSTRAINT [DF_performance_reviews_updated_at] DEFAULT SYSUTCDATETIME(),
    CONSTRAINT [PK_performance_reviews] PRIMARY KEY ([id]),
    CONSTRAINT [UQ_performance_reviews_public_id] UNIQUE ([public_id]),
    CONSTRAINT [FK_performance_reviews_employee_id] FOREIGN KEY ([employee_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [FK_performance_reviews_reviewer_id] FOREIGN KEY ([reviewer_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [CK_performance_reviews_rating] CHECK ([rating] IN (
        'exceeds_expectations', 'meets_expectations', 'below_expectations', 'needs_improvement')),
    CONSTRAINT [CK_performance_reviews_score] CHECK ([score] BETWEEN 1.0 AND 5.0),
    CONSTRAINT [CK_performance_reviews_period] CHECK ([period] LIKE '[0-9][0-9][0-9][0-9]-H[12]'),
    CONSTRAINT [CK_performance_reviews_reviewer] CHECK ([reviewer_id] <> [employee_id])
);
-- Estimated row size: 4 + 16 + 4 + 4 + 7 + 5 + 18 + 76 + 3 + 1 + 7 + 7 = ~152 bytes
-- Plus row overhead (~14 bytes) = ~166 bytes per row
-- 1 million rows ≈ 158 MB (uncompressed, indexes not included)
GO

------------------------------------------------------------
-- TABLE DESCRIPTION
------------------------------------------------------------
EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Semi-annual employee performance reviews.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews';
GO

------------------------------------------------------------
-- COLUMN DESCRIPTIONS
------------------------------------------------------------

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Internal numeric key, used by foreign keys and never exposed outside the system. INT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Public identifier of the review, the only one shown to APIs and users. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'public_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee being reviewed. Refers to human_resources.employees.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'employee_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Employee who wrote the review; never the person reviewed. Refers to human_resources.employees.id (foreign key). INT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'reviewer_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Half-year being reviewed, format YYYY-H1 or YYYY-H2. One review per employee per period among records that are not deleted. CHAR(7).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'period';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Numeric grade from 1.0 to 5.0. Independent of rating, so the two can contradict each other. DECIMAL(3, 2).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'score';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Verbal grade: exceeds_expectations, meets_expectations, below_expectations or needs_improvement. VARCHAR(20).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'rating';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Reviewer comments. NVARCHAR(80).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'comments';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date the review was recorded. DATE.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'reviewed_on';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Record status: 1 = active, 0 = soft deleted. Higher values are reserved for business rules. TINYINT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'status';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time the record was created, in UTC. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'created_at';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Date and time of the last change, in UTC. The backend must set it on every update. DATETIME2(3).',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'updated_at';
GO
