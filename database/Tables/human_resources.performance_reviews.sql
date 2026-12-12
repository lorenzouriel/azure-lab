-- Semi-annual performance reviews: the lab's deliberate counter-example,
-- not partitioned and clustered on a random GUID.
CREATE TABLE [human_resources].[performance_reviews]
(
    [id]          UNIQUEIDENTIFIER NOT NULL,
    [employee_id] UNIQUEIDENTIFIER NOT NULL,
    [reviewer_id] UNIQUEIDENTIFIER NOT NULL,
    [period]      CHAR(7)          NOT NULL,
    [score]       DECIMAL(3, 2)    NOT NULL,
    [rating]      VARCHAR(20)      NOT NULL,
    [comments]    NVARCHAR(80)     NOT NULL,
    [reviewed_at] DATE             NOT NULL,
    CONSTRAINT [PK_performance_reviews] PRIMARY KEY CLUSTERED ([id]),
    CONSTRAINT [CK_performance_reviews_rating] CHECK ([rating] IN (
        'exceeds_expectations', 'meets_expectations', 'below_expectations', 'needs_improvement')),
    CONSTRAINT [CK_performance_reviews_score] CHECK ([score] BETWEEN 1.0 AND 5.0),
    CONSTRAINT [CK_performance_reviews_period] CHECK ([period] LIKE '[0-9][0-9][0-9][0-9]-H[12]')
);
GO
