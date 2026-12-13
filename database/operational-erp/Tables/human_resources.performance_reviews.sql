-- Semi-annual employee performance reviews.
CREATE TABLE [human_resources].[performance_reviews]
(
    [id]          UNIQUEIDENTIFIER NOT NULL, -- 16 bytes
    [employee_id] INT              NOT NULL, --  4 bytes
    [reviewer_id] INT              NOT NULL, --  4 bytes
    [period]      CHAR(7)          NOT NULL, -- 7 bytes
    [score]       DECIMAL(3, 2)    NOT NULL, -- 5 bytes
    [rating]      VARCHAR(20)      NOT NULL, -- ~18 bytes avg (20 bytes max)
    [comments]    NVARCHAR(80)     NOT NULL, -- ~76 bytes avg (160 bytes max)
    [reviewed_at] DATE             NOT NULL, -- 3 bytes
    CONSTRAINT [PK_performance_reviews] PRIMARY KEY ([id]),
    CONSTRAINT [CK_performance_reviews_rating] CHECK ([rating] IN (
        'exceeds_expectations', 'meets_expectations', 'below_expectations', 'needs_improvement')),
    CONSTRAINT [CK_performance_reviews_score] CHECK ([score] BETWEEN 1.0 AND 5.0),
    CONSTRAINT [CK_performance_reviews_period] CHECK ([period] LIKE '[0-9][0-9][0-9][0-9]-H[12]'),
    CONSTRAINT [FK_performance_reviews_employee_id] FOREIGN KEY ([employee_id])
        REFERENCES [human_resources].[employees] ([id]),
    CONSTRAINT [FK_performance_reviews_reviewer_id] FOREIGN KEY ([reviewer_id])
        REFERENCES [human_resources].[employees] ([id])
);
-- Estimated row size: 16 + 4 + 4 + 7 + 5 + 18 + 76 + 3 = ~133 bytes
-- Plus row overhead (~13 bytes) = ~146 bytes per row
-- 1 million rows ≈ 139 MB (uncompressed, indexes not included)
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
    @value = N'Unique identifier of the review. UNIQUEIDENTIFIER.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'id';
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
    @value = N'Employee who wrote the review. Refers to human_resources.employees.id (foreign key). Nothing prevents a self-review. INT.',
    @level0type = N'Schema', @level0name = N'human_resources',
    @level1type = N'Table',  @level1name = N'performance_reviews',
    @level2type = N'Column', @level2name = N'reviewer_id';
GO

EXEC sp_addextendedproperty
    @name = N'MS_Description',
    @value = N'Half-year being reviewed, format YYYY-H1 or YYYY-H2. Not tied to reviewed_at. CHAR(7).',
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
    @level2type = N'Column', @level2name = N'reviewed_at';
GO
