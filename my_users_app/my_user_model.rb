require 'sqlite3'
require 'ostruct'

class User
    DB_NAME = 'db.sql'

    def self.create_table_if_not_exists # Create the users table if it doesn't exist
        db = SQLite3::Database.new(DB_NAME)
        db.results_as_hash = true
        sql = <<-SQL
            CREATE TABLE IF NOT EXISTS users(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                firstname TEXT NOT NULL,
                lastname TEXT NOT NULL,
                age INTEGER NOT NULL,
                password TEXT NOT NULL,
                email TEXT NOT NULL
            );
        SQL
        db.execute(sql)
        db.close
    end

    create_table_if_not_exists # Called at load time to ensure table

    def self.create(user_info) # Class method to create a new user in the database (returns the user hash)
        create_table_if_not_exists
        db = SQLite3::Database.new(DB_NAME)
        db.results_as_hash = true

        firstname = user_info[:firstname]
        lastname = user_info[:lastname]
        age = user_info[:age]
        password = user_info[:password]
        email = user_info[:email]

    #Check if have all required data 
        if firstname.nil? || lastname.nil? || age.nil? || password.nil? || email.nil?
            db.close
            puts "Error: Missing required user information"
            return nil
        end

        sql = "INSERT INTO users (firstname, lastname, age, password, email) VALUES (?, ?, ?, ?, ?)"
        db.execute(sql, [firstname, lastname, age, password, email])
        user_id = db.last_insert_row_id
        result = db.execute("SELECT * FROM users WHERE id = ?", [user_id])
        db.close
        result.empty? ? nil : OpenStruct.new(result[0])
    end    

    

    def self.find(user_id) # Class method to find a user by ID
        create_table_if_not_exists
        return nil if user_id.nil? # Check if valid ID
        db = SQLite3::Database.new(DB_NAME)
        db.results_as_hash = true
        result = db.execute("SELECT * FROM users WHERE id = ?", [user_id])
        db.close
        result.empty? ? nil : OpenStruct.new(result[0])
    end

    def self.all # Class method to get all ussers from database
        create_table_if_not_exists
        db = SQLite3::Database.new(DB_NAME)
        db.results_as_hash = true
        results = db.execute("SELECT * FROM users")
        db.close
        users_hash = {}
        results.each { |user| users_hash[user['id']] = user }
        users_hash     
    end

    def self.update(user_id, attribute, value) # Class method to updates attributes of a user
        create_table_if_not_exists
        return nil if user_id.nil? || attribute.nil? || value.nil?
        attribute = attribute.to_s # converting attribute to string as Qwasar test expects string
        valid_attributes = ['firstname', 'lastname', 'age', 'password', 'email']
        unless valid_attributes.include?(attribute)
            return nil
        end
        db = SQLite3::Database.new(DB_NAME)
        db.results_as_hash = true
        db.execute("UPDATE users SET #{attribute} = ? WHERE id = ?", [value, user_id])
        result = db.execute("SELECT * FROM users WHERE id = ?", [user_id])
        db.close
        result.empty? ? nil : OpenStruct.new(result[0])
    end        

    def self.destroy(user_id) # Class method to delete a user from database permanantly
        create_table_if_not_exists
        return false if user_id.nil?
        db = SQLite3::Database.new(DB_NAME)
        db.results_as_hash = true
        result = db.execute("SELECT * FROM users WHERE id = ?", [user_id])
        if result.empty?
            db.close
            return false
        end
        db.execute("DELETE FROM users WHERE id = ?", [user_id])
        db.close
        true
    end  
end