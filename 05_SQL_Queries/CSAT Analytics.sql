USE project_csat_analytics;
SHOW TABLES;
DESCRIBE CSAT;
SELECT * FROM CSAT LIMIT 10;

# Verify total records
SELECT COUNT(*) AS total_records FROM CSAT;

# Check duplicate records
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT id) AS unique_ids,
    COUNT(*) - COUNT(DISTINCT id) AS duplicate_ids
FROM CSAT;

# Missing values and blank records
SELECT
    COUNT(*) AS total_records,
	SUM(customer_name IS NULL OR TRIM(customer_name) = '') AS missing_customer_name,
	SUM(sentiment IS NULL OR TRIM(sentiment) = '') AS missing_sentiment,
	SUM(csat_score IS NULL) AS missing_csat_score,
	SUM(call_timestamp IS NULL OR TRIM(call_timestamp) = '') AS missing_timestamp,
	SUM(Call_Day IS NULL) AS missing_call_day,
	SUM(reason IS NULL OR TRIM(reason) = '') AS missing_reason,
	SUM(city IS NULL OR TRIM(city) = '') AS missing_city,
	SUM(state IS NULL OR TRIM(state) = '') AS missing_state,
	SUM(channel IS NULL OR TRIM(channel) = '') AS missing_channel,
	SUM(response_time IS NULL OR TRIM(response_time) = '') AS missing_response_time,
	SUM(call_duration_in_minutes IS NULL) AS missing_duration,
	SUM(call_center IS NULL OR TRIM(call_center) = '') AS missing_call_center
FROM CSAT;

# CSAT score distribution
SELECT
    csat_score,
    COUNT(*) AS total_calls,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT),
        2
    ) AS percentage
FROM CSAT
GROUP BY csat_score
ORDER BY csat_score;

# Sentiment distribution
SELECT
    sentiment,
    COUNT(*) AS total_calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM CSAT),
        2
    ) AS percentage
FROM CSAT
GROUP BY sentiment
ORDER BY total_calls DESC;

# Sentiment vs CSAT score
SELECT
    sentiment,
    csat_score,
    COUNT(*) AS total_calls,
    ROUND(
        COUNT(*) * 100.0 /
        (
            SELECT COUNT(*)
            FROM CSAT AS C2
            WHERE C2.sentiment = C1.sentiment
        ),
        2
    ) AS percentage_within_sentiment
FROM CSAT AS C1
GROUP BY
    sentiment,
    csat_score
ORDER BY
    sentiment,
    csat_score;
    
# Investigate CSAT score patterns
SELECT
    sentiment,
    COUNT(*) AS rated_calls,
    ROUND(AVG(csat_score), 2) AS average_csat,
    MIN(csat_score) AS minimum_score,
    MAX(csat_score) AS maximum_score
FROM CSAT
WHERE csat_score > 0
GROUP BY sentiment
ORDER BY average_csat DESC;

# Categorical data-quality assessment
SELECT DISTINCT reason FROM CSAT ORDER BY reason;

SELECT DISTINCT channel FROM CSAT ORDER BY channel;

SELECT DISTINCT response_time FROM CSAT ORDER BY response_time;

SELECT DISTINCT call_center FROM CSAT ORDER BY call_center;

# Frequency and percentage analysis
SELECT
    reason,
    COUNT(*) AS total_calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM CSAT),
        2
    ) AS call_percentage
FROM CSAT
GROUP BY reason
ORDER BY total_calls DESC;

# Communication channel distribution
SELECT
    channel,
    COUNT(*) AS total_calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM CSAT),
        2
    ) AS call_percentage
FROM CSAT
GROUP BY channel
ORDER BY total_calls DESC;

# Response time / SLA distribution
SELECT
    response_time,
    COUNT(*) AS total_calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM CSAT),
        2
    ) AS call_percentage
FROM CSAT
GROUP BY response_time
ORDER BY total_calls DESC;

# Call center distribution
SELECT
    call_center,
    COUNT(*) AS total_calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM CSAT),
        2
    ) AS call_percentage
FROM CSAT
GROUP BY call_center
ORDER BY total_calls DESC;

# Call center vs SLA performance
SELECT
    call_center,
    response_time,
    COUNT(*) AS total_calls,
    ROUND(
        COUNT(*) * 100.0 /
        (
            SELECT COUNT(*)
            FROM CSAT C2
            WHERE C2.call_center = C1.call_center
        ),
        2
    ) AS percentage_within_center
FROM CSAT C1
GROUP BY
    call_center,
    response_time
ORDER BY
    call_center,
    total_calls DESC;
    
# CSAT performance by call center
SELECT
    call_center,
    COUNT(*) AS total_calls,

    SUM(CASE
        WHEN csat_score > 0 THEN 1
        ELSE 0
    END) AS rated_calls,

    ROUND(
        AVG(CASE
            WHEN csat_score > 0 THEN csat_score
        END), 2
    ) AS average_csat,

    ROUND(
        SUM(CASE
            WHEN csat_score > 0 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS survey_coverage_percentage

FROM CSAT
GROUP BY call_center
ORDER BY average_csat DESC;

# Response time vs customer satisfaction
SELECT
    response_time,
    COUNT(*) AS total_calls,

    SUM(CASE
        WHEN csat_score > 0 THEN 1
        ELSE 0
    END) AS rated_calls,

    ROUND(
        AVG(CASE
            WHEN csat_score > 0 THEN csat_score
        END), 2
    ) AS average_csat,

    ROUND(
        SUM(CASE
            WHEN csat_score > 0 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS survey_coverage

FROM CSAT
GROUP BY response_time
ORDER BY average_csat DESC;

# Call reason vs customer satisfaction
# Which customer issue category has the lowest customer satisfaction?
SELECT
    reason,
    COUNT(*) AS total_calls,

    SUM(CASE
        WHEN csat_score > 0 THEN 1
        ELSE 0
    END) AS rated_calls,

    ROUND(
        AVG(CASE
            WHEN csat_score > 0 THEN csat_score
        END), 2
    ) AS average_csat,

    ROUND(
        SUM(CASE
            WHEN csat_score > 0 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS survey_coverage

FROM CSAT
GROUP BY reason
ORDER BY average_csat DESC;

# Communication channel vs customer satisfaction
SELECT
    channel,
    COUNT(*) AS total_calls,

    SUM(CASE
        WHEN csat_score > 0 THEN 1
        ELSE 0
    END) AS rated_calls,

    ROUND(
        AVG(CASE
            WHEN csat_score > 0 THEN csat_score
        END), 2
    ) AS average_csat,

    ROUND(
        SUM(CASE
            WHEN csat_score > 0 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS survey_coverage

FROM CSAT
GROUP BY channel
ORDER BY average_csat DESC;

# Day-wise call distribution
SELECT
    Call_Day,
    COUNT(*) AS total_calls
FROM CSAT
GROUP BY Call_Day
ORDER BY Call_Day;

# Investigate call timestamps
SELECT call_timestamp FROM CSAT LIMIT 20;

SELECT
    MIN(call_timestamp) AS earliest_timestamp,
    MAX(call_timestamp) AS latest_timestamp
FROM CSAT;

# Validate and standardize timestamps
SELECT
    COUNT(*) AS total_records,

    SUM(
        STR_TO_DATE(
            REPLACE(call_timestamp, '-', '/'),
            '%m/%d/%Y'
        ) IS NOT NULL
    ) AS valid_timestamps,

    SUM(
        STR_TO_DATE(
            REPLACE(call_timestamp, '-', '/'),
            '%m/%d/%Y'
        ) IS NULL
    ) AS invalid_timestamps

FROM CSAT;

# Verify actual date range
SELECT
    MIN(
        STR_TO_DATE(
            REPLACE(call_timestamp, '-', '/'),
            '%m/%d/%Y'
        )
    ) AS earliest_date,

    MAX(
        STR_TO_DATE(
            REPLACE(call_timestamp, '-', '/'),
            '%m/%d/%Y'
        )
    ) AS latest_date

FROM CSAT;

# Validate Call_Day against timestamp
SELECT
    COUNT(*) AS total_records,

    SUM(
        Call_Day = DAY(
            STR_TO_DATE(
                REPLACE(call_timestamp, '-', '/'),
                '%m/%d/%Y'
            )
        )
    ) AS matching_days,

    SUM(
        Call_Day <> DAY(
            STR_TO_DATE(
                REPLACE(call_timestamp, '-', '/'),
                '%m/%d/%Y'
            )
        )
    ) AS mismatching_days

FROM CSAT;

# Call duration analysis
SELECT
    COUNT(*) AS total_records,
    MIN(call_duration_in_minutes) AS minimum_duration,
    MAX(call_duration_in_minutes) AS maximum_duration,
    ROUND(AVG(call_duration_in_minutes), 2) AS average_duration,
    ROUND(AVG(call_duration_in_minutes), 2) AS mean_duration
FROM CSAT;

SELECT
    call_duration_in_minutes,
    COUNT(*) AS total_calls
FROM CSAT
GROUP BY call_duration_in_minutes
ORDER BY call_duration_in_minutes;

# Calculate Q1, Median and Q3
SELECT
    MIN(CASE
        WHEN cumulative_count >= CEIL(total_records * 0.25)
        THEN duration
    END) AS Q1,

    MIN(CASE
        WHEN cumulative_count >= CEIL(total_records * 0.50)
        THEN duration
    END) AS Median,

    MIN(CASE
        WHEN cumulative_count >= CEIL(total_records * 0.75)
        THEN duration
    END) AS Q3

FROM (
    SELECT
        d.call_duration_in_minutes AS duration,

        (SELECT COUNT(*)
         FROM CSAT c2
         WHERE c2.call_duration_in_minutes <= d.call_duration_in_minutes
        ) AS cumulative_count,

        (SELECT COUNT(*) FROM CSAT) AS total_records

    FROM (
        SELECT DISTINCT call_duration_in_minutes
        FROM CSAT
    ) d
) AS quartile_data;

# Calculate standard deviation
SELECT
    ROUND(AVG(call_duration_in_minutes), 2) AS Average_Duration,
    ROUND(STDDEV_POP(call_duration_in_minutes), 2) AS Standard_Deviation
FROM CSAT;

# Check whether call duration is associated with CSAT
SELECT
    csat_score,
    COUNT(*) AS Total_Calls,
    ROUND(AVG(call_duration_in_minutes), 2) AS Average_Call_Duration
FROM CSAT
WHERE csat_score > 0
GROUP BY csat_score
ORDER BY csat_score;

# Compare call duration by sentiment
SELECT
    sentiment,
    COUNT(*) AS Total_Calls,
    ROUND(AVG(call_duration_in_minutes), 2) AS Average_Duration,
    ROUND(STDDEV_POP(call_duration_in_minutes), 2) AS Std_Deviation
FROM CSAT
GROUP BY sentiment
ORDER BY Average_Duration DESC;

# Analyze daily call trends
SELECT
    STR_TO_DATE(
        REPLACE(call_timestamp, '-', '/'),
        '%m/%d/%Y'
    ) AS Call_Date,
    COUNT(*) AS Total_Calls
FROM CSAT
GROUP BY Call_Date
ORDER BY Call_Date;

# Investigate October 31
SELECT
    call_timestamp,
    COUNT(*) AS Total_Calls
FROM CSAT
WHERE STR_TO_DATE(
    REPLACE(call_timestamp, '-', '/'),
    '%m/%d/%Y'
) = '2020-10-31'
GROUP BY call_timestamp
ORDER BY call_timestamp;

# Check whether October 31 has a valid customer record
SELECT
    id, customer_name, sentiment, csat_score, reason, city, state, channel, response_time, call_duration_in_minutes, call_center
FROM CSAT
WHERE STR_TO_DATE(
    REPLACE(call_timestamp, '-', '/'),
    '%m/%d/%Y'
) = '2020-10-31';

# Establish the normal daily call-volume baseline
SELECT
    ROUND(AVG(daily_calls), 2) AS Average_Daily_Calls,
    MIN(daily_calls) AS Minimum_Daily_Calls,
    MAX(daily_calls) AS Maximum_Daily_Calls
FROM (
    SELECT
        STR_TO_DATE(
            REPLACE(call_timestamp, '-', '/'),
            '%m/%d/%Y'
        ) AS Call_Date,
        COUNT(*) AS daily_calls
    FROM CSAT
    GROUP BY Call_Date
    HAVING Call_Date < '2020-10-31'
) AS daily_summary;

# Analyze calls by reason
SELECT
    reason,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT),
        2
    ) AS Percentage
FROM CSAT
GROUP BY reason
ORDER BY Total_Calls DESC;

# Analyze CSAT by call reason
SELECT
    reason,
    COUNT(*) AS Total_Calls,

    SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        AS Rated_Calls,

    ROUND(
        AVG(CASE WHEN csat_score > 0 THEN csat_score END),
        2
    ) AS Average_CSAT,

    ROUND(
        SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS Rating_Coverage_Percentage

FROM CSAT
GROUP BY reason
ORDER BY Average_CSAT DESC;

# Analyze customer contact channels
SELECT
    channel,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT),
        2
    ) AS Percentage
FROM CSAT
GROUP BY channel
ORDER BY Total_Calls DESC;

# Analyze CSAT by contact channel
SELECT
    channel,
    COUNT(*) AS Total_Calls,

    SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        AS Rated_Calls,

    ROUND(
        AVG(CASE WHEN csat_score > 0 THEN csat_score END),
        2
    ) AS Average_CSAT,

    ROUND(
        SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS Rating_Coverage_Percentage

FROM CSAT
GROUP BY channel
ORDER BY Average_CSAT DESC;

# Analyze response-time performance
SELECT
    response_time,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT),
        2
    ) AS Percentage
FROM CSAT
GROUP BY response_time
ORDER BY Total_Calls DESC;

# Compare CSAT by response-time category
SELECT
    response_time,
    COUNT(*) AS Total_Calls,

    SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        AS Rated_Calls,

    ROUND(
        AVG(CASE WHEN csat_score > 0 THEN csat_score END),
        2
    ) AS Average_CSAT,

    ROUND(
        SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS Rating_Coverage_Percentage

FROM CSAT
GROUP BY response_time
ORDER BY Average_CSAT DESC;

# Analyze calls by state
SELECT
    state,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT),
        2
    ) AS Percentage
FROM CSAT
GROUP BY state
ORDER BY Total_Calls DESC;

# Prepare geographical analysis
SELECT
    COUNT(DISTINCT state) AS Total_States,
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT city) AS Total_Cities
FROM CSAT;

# Analyze top 10 cities
SELECT
    city,
    state,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM CSAT),
        2
    ) AS Percentage
FROM CSAT
GROUP BY city, state
ORDER BY Total_Calls DESC
LIMIT 10;

# Prepare the response-time performance by call center
SELECT
    call_center,
    response_time,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM CSAT c2
         WHERE c2.call_center = CSAT.call_center),
        2
    ) AS Percentage
FROM CSAT
GROUP BY call_center, response_time
ORDER BY call_center, Total_Calls DESC;

# Compare CSAT across call centers
SELECT
    call_center,
    COUNT(*) AS Total_Calls,

    SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        AS Rated_Calls,

    ROUND(
        AVG(CASE WHEN csat_score > 0 THEN csat_score END),
        2
    ) AS Average_CSAT,

    ROUND(
        SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS Rating_Coverage_Percentage

FROM CSAT
GROUP BY call_center
ORDER BY Average_CSAT DESC;

# Analyze sentiment by call reason
SELECT
    reason,
    sentiment,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM CSAT c2
         WHERE c2.reason = CSAT.reason),
        2
    ) AS Percentage
FROM CSAT
GROUP BY reason, sentiment
ORDER BY reason, Total_Calls DESC;

# Analyze sentiment by contact channel
SELECT
    channel,
    sentiment,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM CSAT c2
         WHERE c2.channel = CSAT.channel),
        2
    ) AS Percentage
FROM CSAT
GROUP BY channel, sentiment
ORDER BY channel, Total_Calls DESC;

# Analyze sentiment by call center
SELECT
    call_center,
    sentiment,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM CSAT c2
         WHERE c2.call_center = CSAT.call_center),
        2
    ) AS Percentage
FROM CSAT
GROUP BY call_center, sentiment
ORDER BY call_center, Total_Calls DESC;

# Analyze CSAT by sentiment
SELECT
    sentiment,
    csat_score,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM CSAT c2
         WHERE c2.sentiment = CSAT.sentiment),
        2
    ) AS Percentage
FROM CSAT
GROUP BY sentiment, csat_score
ORDER BY
    CASE sentiment
        WHEN 'Very Negative' THEN 1
        WHEN 'Negative' THEN 2
        WHEN 'Neutral' THEN 3
        WHEN 'Positive' THEN 4
        WHEN 'Very Positive' THEN 5
    END,
    csat_score;
    
# Analyze CSAT score distribution by channel
SELECT
    channel,
    csat_score,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM CSAT c2
         WHERE c2.channel = CSAT.channel),
        2
    ) AS Percentage
FROM CSAT
GROUP BY channel, csat_score
ORDER BY
    channel,
    csat_score;

# Compare average CSAT by channel and sentiment
SELECT
    channel,
    sentiment,
    COUNT(*) AS Rated_Calls,
    ROUND(AVG(csat_score), 2) AS Average_CSAT
FROM CSAT
WHERE csat_score > 0
GROUP BY channel, sentiment
ORDER BY channel, sentiment;

# Analyze call duration by contact channel
SELECT
    channel,
    COUNT(*) AS Total_Calls,
    ROUND(AVG(call_duration_in_minutes), 2) AS Average_Duration,
    ROUND(STDDEV_POP(call_duration_in_minutes), 2) AS Std_Deviation,
    MIN(call_duration_in_minutes) AS Minimum_Duration,
    MAX(call_duration_in_minutes) AS Maximum_Duration
FROM CSAT
GROUP BY channel
ORDER BY Average_Duration DESC;

# Analyze daily call volume by channel
SELECT
    STR_TO_DATE(
        REPLACE(call_timestamp, '-', '/'),
        '%m/%d/%Y'
    ) AS Call_Date,
    channel,
    COUNT(*) AS Total_Calls
FROM CSAT
GROUP BY Call_Date, channel
ORDER BY Call_Date, channel;

# Analyze call reasons by contact channel
SELECT
    channel,
    reason,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (
            SELECT COUNT(*)
            FROM CSAT c2
            WHERE c2.channel = CSAT.channel
        ),
        2
    ) AS Percentage
FROM CSAT
GROUP BY channel, reason
ORDER BY channel, Total_Calls DESC;

# Analyze CSAT by call reason and channel
SELECT
    channel,
    reason,
    COUNT(*) AS Total_Calls,

    SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        AS Rated_Calls,

    ROUND(
        AVG(CASE WHEN csat_score > 0 THEN csat_score END),
        2
    ) AS Average_CSAT,

    ROUND(
        SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS Rating_Coverage

FROM CSAT
GROUP BY channel, reason
ORDER BY Average_CSAT DESC;

# Analyze the relationship between call duration and response-time category
SELECT
    response_time,
    COUNT(*) AS Total_Calls,
    ROUND(AVG(call_duration_in_minutes), 2) AS Average_Duration,
    ROUND(STDDEV_POP(call_duration_in_minutes), 2) AS Std_Deviation,
    MIN(call_duration_in_minutes) AS Minimum_Duration,
    MAX(call_duration_in_minutes) AS Maximum_Duration
FROM CSAT
GROUP BY response_time
ORDER BY Average_Duration DESC;

# Analyze sentiment by response-time category
SELECT
    response_time,
    sentiment,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (
            SELECT COUNT(*)
            FROM CSAT c2
            WHERE c2.response_time = CSAT.response_time
        ),
        2
    ) AS Percentage
FROM CSAT
GROUP BY response_time, sentiment
ORDER BY response_time, Total_Calls DESC;

# Analyse response time by reason
SELECT
    reason,
    response_time,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (
            SELECT COUNT(*)
            FROM CSAT c2
            WHERE c2.reason = CSAT.reason
        ),
        2
    ) AS Percentage
FROM CSAT
GROUP BY reason, response_time
ORDER BY reason, Total_Calls DESC;

# Analyse CSAT scores by call reason and response time
SELECT
    reason,
    response_time,
    COUNT(*) AS Total_Calls,
    SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END) AS Rated_Calls,
    ROUND(
        AVG(CASE WHEN csat_score > 0 THEN csat_score END),
        2
    ) AS Average_CSAT
FROM CSAT
GROUP BY reason, response_time
ORDER BY reason, response_time;

# Analyse call volume by call center and reason
SELECT
    call_center,
    reason,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (
            SELECT COUNT(*)
            FROM CSAT c2
            WHERE c2.call_center = CSAT.call_center
        ),
        2
    ) AS Percentage
FROM CSAT
GROUP BY call_center, reason
ORDER BY call_center, Total_Calls DESC;

# Analyse CSAT by call center and reason
SELECT
    call_center,
    reason,
    COUNT(*) AS Total_Calls,
    SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END) AS Rated_Calls,
    ROUND(
        AVG(CASE WHEN csat_score > 0 THEN csat_score END),
        2
    ) AS Average_CSAT
FROM CSAT
GROUP BY call_center, reason
ORDER BY call_center, reason;

# Analyse call volume by day of the week
SELECT
    DAYNAME(STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y')) AS Day_Name,
    COUNT(*) AS Total_Calls
FROM CSAT
GROUP BY DAYOFWEEK(
    STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y')
), Day_Name
ORDER BY DAYOFWEEK(
    STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y')
);

# Analyse sentiment by day of the week
SELECT
    DAYNAME(
        STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y')
    ) AS Day_Name,
    sentiment,
    COUNT(*) AS Total_Calls
FROM CSAT
GROUP BY
    DAYOFWEEK(
        STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y')
    ),
    Day_Name,
    sentiment
ORDER BY
    DAYOFWEEK(
        STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y')
    ),
    Total_Calls DESC;
    
# Analyse average CSAT by day of the week
SELECT
    DAYNAME(
        STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y')
    ) AS Day_Name,
    COUNT(*) AS Total_Calls,
    SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END) AS Rated_Calls,
    ROUND(
        AVG(CASE WHEN csat_score > 0 THEN csat_score END),
        2
    ) AS Average_CSAT
FROM CSAT
GROUP BY
    DAYOFWEEK(
        STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y')
    ),
    Day_Name
ORDER BY DAYOFWEEK(
    STR_TO_DATE(REPLACE(call_timestamp, '-', '/'), '%m/%d/%Y')
);

# Analyse average CSAT by individual date
SELECT
    STR_TO_DATE(
        REPLACE(call_timestamp, '-', '/'),
        '%m/%d/%Y'
    ) AS Call_Date,
    COUNT(*) AS Total_Calls,
    SUM(CASE WHEN csat_score > 0 THEN 1 ELSE 0 END) AS Rated_Calls,
    ROUND(
        AVG(CASE WHEN csat_score > 0 THEN csat_score END),
        2
    ) AS Average_CSAT
FROM CSAT
GROUP BY Call_Date
ORDER BY Call_Date;

# Analyse CSAT score distribution by sentiment
SELECT
    sentiment,
    csat_score,
    COUNT(*) AS Total_Calls,
    ROUND(
        COUNT(*) * 100.0 /
        (
            SELECT COUNT(*)
            FROM CSAT c2
            WHERE c2.sentiment = CSAT.sentiment
        ),
        2
    ) AS Percentage
FROM CSAT
WHERE csat_score > 0
GROUP BY sentiment, csat_score
ORDER BY
    FIELD(
        sentiment,
        'Very Negative',
        'Negative',
        'Neutral',
        'Positive',
        'Very Positive'
    ),
    csat_score;
    
# Check whether sentiment and CSAT score combinations are consistent
SELECT
    csat_score,
    COUNT(DISTINCT sentiment) AS Sentiment_Count,
    GROUP_CONCAT(DISTINCT sentiment ORDER BY sentiment) AS Sentiments
FROM CSAT
WHERE csat_score > 0
GROUP BY csat_score
ORDER BY csat_score;

# Final data-quality check – category consistency
SELECT
    'sentiment' AS Column_Name,
    COUNT(DISTINCT sentiment) AS Unique_Values
FROM CSAT

UNION ALL

SELECT
    'reason',
    COUNT(DISTINCT reason)
FROM CSAT

UNION ALL

SELECT
    'channel',
    COUNT(DISTINCT channel)
FROM CSAT

UNION ALL

SELECT
    'response_time',
    COUNT(DISTINCT response_time)
FROM CSAT

UNION ALL

SELECT
    'call_center',
    COUNT(DISTINCT call_center)
FROM CSAT;

# Check spaces and capitalization
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN sentiment <> TRIM(sentiment) THEN 1 ELSE 0 END) AS Sentiment_Space_Issues,
    SUM(CASE WHEN reason <> TRIM(reason) THEN 1 ELSE 0 END) AS Reason_Space_Issues,
    SUM(CASE WHEN channel <> TRIM(channel) THEN 1 ELSE 0 END) AS Channel_Space_Issues,
    SUM(CASE WHEN response_time <> TRIM(response_time) THEN 1 ELSE 0 END) AS Response_Time_Space_Issues,
    SUM(CASE WHEN call_center <> TRIM(call_center) THEN 1 ELSE 0 END) AS Call_Center_Space_Issues
FROM CSAT;

# Check capitalization consistency
SELECT DISTINCT sentiment AS Category
FROM CSAT
ORDER BY sentiment;

# Validate the Reason column
SELECT DISTINCT reason AS Category
FROM CSAT
ORDER BY reason;

# Validate the Channel column
SELECT DISTINCT channel AS Category
FROM CSAT
ORDER BY channel;

# Validate the Response Time column
SELECT DISTINCT response_time AS Category
FROM CSAT
ORDER BY response_time;
    
# Validate the Call Center column
SELECT DISTINCT call_center AS Category
FROM CSAT
ORDER BY call_center;