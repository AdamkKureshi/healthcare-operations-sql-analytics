# Security Notes

This project uses simulated healthcare operations data for portfolio demonstration purposes. No real patient records or personally identifiable health information are included.

## Security Considerations

The project follows basic database security and responsible data handling principles:

- The SQLite database file is excluded from version control using `.gitignore`.
- No real patient or facility records are used.
- The dashboard does not allow users to write, edit, or delete database records.
- SQL queries are predefined and stored in project files.
- User-generated SQL execution is not enabled.
- Database access is limited to read-only analytical reporting.
- The project structure separates schema, seed data, queries, documentation, and outputs.
- The database path can be moved to environment configuration in future versions.

## SQL Injection Awareness

The current dashboard uses predefined SQL queries and does not accept free-text SQL input from users. This reduces SQL injection exposure.

If filters or user inputs are added in future versions, parameterized SQL queries should be used instead of string interpolation.

Example safe pattern:

```python
query = "SELECT * FROM facilities WHERE district = ?"
df = pd.read_sql_query(query, conn, params=(selected_district,))