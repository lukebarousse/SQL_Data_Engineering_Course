/*
Question: What are the most optimal skills for data engineers—balancing both demand and salary?
- Create a ranking column that combines demand count and median salary to identify the most valuable skills.
- Focus only on remote Data Engineer positions with specified annual salaries.
- Why?
    - This approach highlights skills that balance market demand and financial reward. It weights core skills appropriately instead of letting rare, outlier skills distort the results.
    - The natural log transformation ensures that both high-salary and widely in-demand skills surface as the most practical and valuable to learn for data engineering careers.
*/

SELECT 
    sd.skills,
    ROUND(MEDIAN(jpf.salary_year_avg), 1) AS median_salary,
    COUNT(jpf.*) AS demand_count,
    ROUND(LN(COUNT(jpf.*)), 1) AS ln_demand_count,
    ROUND((LN(COUNT(jpf.*)) * MEDIAN(jpf.salary_year_avg))/1_000_000, 2) AS optimal_score
FROM job_postings_fact jpf
INNER JOIN skills_job_dim sjd ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim sd ON sjd.skill_id = sd.skill_id
WHERE
    jpf.job_title_short = 'Data Engineer'
    AND jpf.salary_year_avg IS NOT NULL
    AND jpf.job_work_from_home = True 
GROUP BY
    sd.skills
HAVING 
    COUNT(sjd.job_id) >= 100
ORDER BY
    optimal_score DESC
LIMIT 25;

/*
Here's a breakdown of the most optimal skills for Data Engineers, based on both high demand and high salaries:

Top Skills by Optimal Score:
- Terraform leads the list with a $184K median salary and 193 postings, resulting in the highest overall "optimal score".
- Python and SQL dominate demand (over 1100 postings each), with strong median salaries of $135K and $130K, respectively.
- AWS (783 postings, $137K median), Spark (503 postings, $140K median), and Airflow (386 postings, $150K median) are all highly sought-after cloud and big data technologies.
- Kafka offers high compensation ($145K median) and solid demand (292 postings).
- Tools like Snowflake, Azure, and Databricks each have 250–475 postings and median salaries between $128–$137K.

DevOps & Engineering Tools:
- Airflow ($150K), Kubernetes ($150.5K), and Docker ($135K) stand out for their mix of demand and top median salaries.
- Git ($140K/208 postings) and Github ($135K/127 postings) have broad utility and competitive compensation.

Noteworthy Languages:
- Java (303 postings, $135K median) and Scala (247 postings, $137K median) remain strong choices for well-paid data engineering roles.
- Go ($140K/113 postings) is another programming language with excellent compensation.

Databases & Cloud:
- Redshift ($130K/274 postings), GCP ($136K/196 postings), Hadoop ($135K/198 postings), NoSQL ($134.4K/193 postings), and MongoDB ($135.8K/136 postings) add to a well-rounded data engineering skill set.
- R, Pyspark, and BigQuery each deliver competitive salaries and meet the threshold for demand.

Summary:
Skills that consistently appear near the top balance a strong combination of market demand (job security) and financial benefit. Python, SQL, AWS, Spark, Airflow, and Terraform are particularly strategic for both immediate opportunities and longer-term career growth in data engineering.

┌────────────┬───────────────┬──────────────┬─────────────────┬───────────────┐
│   skills   │ median_salary │ demand_count │ ln_demand_count │ optimal_score │
│  varchar   │    double     │    int64     │     double      │    double     │
├────────────┼───────────────┼──────────────┼─────────────────┼───────────────┤
│ terraform  │      184000.0 │          193 │             5.3 │          0.98 │
│ python     │      135000.0 │         1133 │             7.0 │          0.95 │
│ aws        │      137320.3 │          783 │             6.7 │          0.92 │
│ sql        │      130000.0 │         1128 │             7.0 │          0.91 │
│ airflow    │      150000.0 │          386 │             6.0 │           0.9 │
│ spark      │      140000.0 │          503 │             6.2 │          0.87 │
│ kafka      │      145000.0 │          292 │             5.7 │          0.83 │
│ snowflake  │      135500.0 │          438 │             6.1 │          0.83 │
│ azure      │      128000.0 │          475 │             6.2 │          0.79 │
│ java       │      135000.0 │          303 │             5.7 │          0.77 │
│ scala      │      137290.5 │          247 │             5.5 │          0.76 │
│ kubernetes │      150500.0 │          147 │             5.0 │          0.75 │
│ databricks │      132750.0 │          266 │             5.6 │          0.74 │
│ git        │      140000.0 │          208 │             5.3 │          0.74 │
│ redshift   │      130000.0 │          274 │             5.6 │          0.73 │
│ gcp        │      136000.0 │          196 │             5.3 │          0.72 │
│ hadoop     │      135000.0 │          198 │             5.3 │          0.72 │
│ nosql      │      134415.0 │          193 │             5.3 │          0.71 │
│ pyspark    │      140000.0 │          152 │             5.0 │           0.7 │
│ docker     │      135000.0 │          144 │             5.0 │          0.68 │
│ mongodb    │      135750.0 │          136 │             4.9 │          0.67 │
│ r          │      134775.0 │          133 │             4.9 │          0.66 │
│ go         │      140000.0 │          113 │             4.7 │          0.66 │
│ github     │      135000.0 │          127 │             4.8 │          0.65 │
│ bigquery   │      135000.0 │          123 │             4.8 │          0.65 │
├────────────┴───────────────┴──────────────┴─────────────────┴───────────────┤
│ 25 rows                                                           5 columns │
└─────────────────────────────────────────────────────────────────────────────┘

*/

/*
Hi Luke,

Thank you for your excellent Data Engineering course. I really enjoyed working on this project and learning from your approach.

I made an improvement to the optimal skills analysis by introducing normalized logarithmic scores for both skill demand and median salary. This gives equal weight to market demand and financial rewards when ranking Data Engineering skills.

I have included the updated SQL query and its findings in this contribution.

I'd appreciate it if you could take a look at my approach and share your thoughts.

Thank you for sharing your knowledge!
*/

WITH optimal_skills AS (
    SELECT
        sd.skills,
        ROUND(MEDIAN(jpf.salary_year_avg), 0) AS median_salary,
        COUNT(*) AS demand_count
    FROM skills_dim AS sd
    INNER JOIN skills_job_dim AS sjd
        ON sd.skill_id = sjd.skill_id
    INNER JOIN job_postings_fact AS jpf
        ON sjd.job_id = jpf.job_id
    WHERE
        jpf.job_title_short = 'Data Engineer'
        AND jpf.job_work_from_home = TRUE
        AND jpf.salary_year_avg IS NOT NULL
    GROUP BY sd.skills
),

normalized_skills AS (
    SELECT
        *,
        LN(demand_count) / LN(MAX(demand_count) OVER()) AS demand_score,
        LN(median_salary) / LN(MAX(median_salary) OVER()) AS salary_score
    FROM optimal_skills
)

SELECT
    skills,
    median_salary,
    demand_count,
    ROUND(demand_score, 2) AS demand_score,
    ROUND(salary_score, 2) AS salary_score,
    ROUND((demand_score + salary_score) / 2, 2) AS optimal_score
FROM normalized_skills
ORDER BY optimal_score DESC
LIMIT 25;

/*
Here is the result and findings:

Findings: Most Optimal Skills for Data Engineers

Based on remote Data Engineer job postings with specified annual salaries, the analysis identifies the following skills as the most valuable by balancing market demand and median salary.

Top Skills by Optimal Score

- SQL and Python lead the ranking with optimal scores of 0.98. They have the highest demand, appearing in 1,128 and 1,133 job postings, respectively, with median salaries of $130K and $135K.
- AWS ranks third with a score of 0.96, appearing in 783 postings and offering a median salary of approximately $137K.
- Spark and Azure follow with scores of 0.93 and 0.92, showing strong demand and competitive salaries.
- Snowflake and Airflow both score 0.91. Airflow stands out with a higher median salary of $150K despite having lower demand than SQL, Python, and AWS.

High-Paying Skills

- Terraform has the highest median salary at $184K, with 193 job postings and an optimal score of 0.87.
- Kubernetes and Airflow also offer attractive median salaries of approximately $150K.
- Kafka stands out with a $145K median salary and 292 job postings.

Other Valuable Skills

- Technologies such as Java, Scala, Databricks, Redshift, and Hadoop also demonstrate a good balance between demand and salary.
- Docker, PySpark, MongoDB, and Git provide additional opportunities, with competitive median salaries and consistent demand.

Summary

The findings suggest that SQL, Python, AWS, Spark, Airflow, and Azure are among the most practical skills for Data Engineers because they combine strong job demand with competitive salaries. Meanwhile, Terraform, Kubernetes, and Kafka are attractive options for professionals seeking specialized skills with higher earning potential.

Overall, developing a combination of programming, cloud computing, database management, and data processing skills can improve career opportunities and earning potential in the remote Data Engineering job market.

┌────────────┬───────────────┬──────────────┬──────────────┬──────────────┬───────────────┐
│   skills   │ median_salary │ demand_count │ demand_score │ salary_score │ optimal_score │
│  varchar   │    double     │    int64     │    double    │    double    │    double     │
├────────────┼───────────────┼──────────────┼──────────────┼──────────────┼───────────────┤
│ sql        │      130000.0 │         1128 │          1.0 │         0.96 │          0.98 │
│ python     │      135000.0 │         1133 │          1.0 │         0.96 │          0.98 │
│ aws        │      137320.0 │          783 │         0.95 │         0.97 │          0.96 │
│ spark      │      140000.0 │          503 │         0.88 │         0.97 │          0.93 │
│ azure      │      128000.0 │          475 │         0.88 │         0.96 │          0.92 │
│ snowflake  │      135500.0 │          438 │         0.86 │         0.96 │          0.91 │
│ airflow    │      150000.0 │          386 │         0.85 │         0.97 │          0.91 │
│ java       │      135000.0 │          303 │         0.81 │         0.96 │          0.89 │
│ kafka      │      145000.0 │          292 │         0.81 │         0.97 │          0.89 │
│ databricks │      132750.0 │          266 │         0.79 │         0.96 │          0.88 │
│ redshift   │      130000.0 │          274 │          0.8 │         0.96 │          0.88 │
│ terraform  │      184000.0 │          193 │         0.75 │         0.99 │          0.87 │
│ scala      │      137290.0 │          247 │         0.78 │         0.97 │          0.87 │
│ hadoop     │      135000.0 │          198 │         0.75 │         0.96 │          0.86 │
│ nosql      │      134415.0 │          193 │         0.75 │         0.96 │          0.86 │
│ git        │      140000.0 │          208 │         0.76 │         0.97 │          0.86 │
│ gcp        │      136000.0 │          196 │         0.75 │         0.96 │          0.86 │
│ docker     │      135000.0 │          144 │         0.71 │         0.96 │          0.84 │
│ kubernetes │      150500.0 │          147 │         0.71 │         0.97 │          0.84 │
│ pyspark    │      140000.0 │          152 │         0.71 │         0.97 │          0.84 │
│ tableau    │      115000.0 │          164 │         0.73 │         0.95 │          0.84 │
│ mongodb    │      135750.0 │          136 │          0.7 │         0.96 │          0.83 │
│ github     │      135000.0 │          127 │         0.69 │         0.96 │          0.83 │
│ sql server │      120000.0 │          139 │          0.7 │         0.95 │          0.83 │
│ r          │      134775.0 │          133 │          0.7 │         0.96 │          0.83 │
└────────────┴───────────────┴──────────────┴──────────────┴──────────────┴───────────────┘

*/

