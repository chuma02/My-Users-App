# Welcome to My Users App
***

## Task
What is the problem? And where is the challenge?
Build a complete web application using the MVC (Model-View-Controller) architecture pattern to manage users. The challenge involves implementing a full-stack solution that includes:
- Database operations (CRUD) with SQLite
- RESTful API with authentication
- Session management for logged-in users
- Dynamic HTML views
- Secure password handling and user authentication

## Description
The problem is solved by separating concerns into three distinct layers:

**Model (my_user_model.rb)**: Handles all database operations using SQLite3. Implements create, read, update, and delete operations for user management with proper error handling and input validation.

**Controller (app.rb)**: Built with Sinatra framework to provide RESTful API endpoints. Manages HTTP requests/responses, implements session-based authentication, and ensures passwords are never exposed in responses. Handles JSON API routes and HTML view rendering.

**View (views/index.html)**: Provides a user-friendly HTML interface displaying all users in a dynamically generated table. The controller reads the template and populates it with real data from the database.

Security features include parameterized SQL queries to prevent injection attacks, password sanitization in all responses, and session-based authentication for protected routes.


## Installation
1. Install required Ruby gem:
```bash
gem install sqlite3 sinatra
```

2. Ensure you have Ruby installed (version 2.7 or higher recommended):
```bash
ruby --version
```

3. Clone or download the project files:
   - `my_user_model.rb`
   - `app.rb`
   - `views/index.html`

## Usage
Starting the Server: bash ruby app.rb
Create a user/ get users/ update password/ etc. - use curl comands
Visit http://localhost:8080/ in browser to see all users displayed in HTML table.

## The Core Team
Jurita Brunava


<span><i>Made at <a href='https://qwasar.io'>Qwasar SV -- Software Engineering School</a></i></span>
<span><img alt='Qwasar SV -- Software Engineering School's Logo' src='https://storage.googleapis.com/qwasar-public/qwasar-logo_50x50.png' width='20px' /></span>
