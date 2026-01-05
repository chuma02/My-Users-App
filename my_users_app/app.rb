#Controller for my_user_app
require 'sinatra' #web framework for Ruby
require 'json'    
require_relative 'my_user_model'

set :views, './views' #telling Sinatra where to find view files
enable :sessions #lets Sinatra track browser sessions (using cookies)
set :bind, '0.0.0.0'   
set :port, 8080        # Default Sinatra port

# Route: GET on / (Home Page)
get '/' do
    users = User.all.values  # Fetch all users (from model) as array
    table_rows = users.map do |u| # Build HTML rows for each user
      "<tr>" \
      + "<td>#{u['firstname']}</td>" \
      + "<td>#{u['lastname']}</td>" \
      + "<td>#{u['age']}</td>" \
      + "<td>#{u['email']}</td>" \
      + "</tr>" 
    end.join("\n")
  
    base = File.read(File.join(settings.views, 'index.html')) # Read base contents of index.html
    html = base.gsub('<!-- USERS_GO_HERE -->', table_rows)
    html # Sinatra returns this as complete HTML
  end

# Route to show all users (GET /users) without passwords
get '/users' do
    users = User.all.values
    clean_users = users.map do |user|
            h = user.to_h
            h.delete('password')
            h
#    clean_users = [] # to remove passwords from each user - use a new array: clean_users
#    users.each do |id, user_hash| # For every user in the hash, collect its details except password
#        user_copy = user_hash.dup    # Create a copy and remove the password field
#        user_copy.delete('password') # Remove the password key
#        clean_users << user_copy     # Add clean user to result
    end
    
    content_type :json            # Tell Sinatra to return JSON
    clean_users.to_json           # Convert Ruby array to JSON and return
end

# Route: to create a new user
post '/users' do 
    # Extract user info from POST form params - creating first individual variables
    firstname = params['firstname']
    lastname = params['lastname']
    age = params['age']
    password = params['password']
    email = params['email']

    if firstname.nil? || lastname.nil? || age.nil? || password.nil? || email.nil? # Adding basic validation - ensure all required fields are present
        status 400 # Bad request
        content_type :json
        return { error: 'Missing required fields' }.to_json
    end  

    user_info = { # Creating user info hash
        firstname: firstname,
        lastname: lastname,
        age: age.to_i,  # Convert age to integer
        password: password,
        email: email
    }

    new_user = User.create(user_info) # Attempt to create the user in the database / User.create returns the full user hash

    if new_user.nil?
        status 500
        content_type :json
        return { error: "Invalid user data" }.to_json
    end
        
    user_hash = new_user.to_h    
    user_hash.delete('password')

    status 201 # Return success response, 201 means "Created"
    content_type :json
    user_hash.to_json
end

#Route: logs in a user
post '/sign_in' do
    email = params['email']
    password = params['password']

    if email.nil? || password.nil? # Error check: Must have both fields
        status 400  # Bad request
        content_type :json
        return { error: 'Email and password required.' }.to_json
    end

    user = User.all.values.find { |u| u['email'] == email && u['password'] == password} # find user by email and password (look up all, then pick the first matching)
    if user.nil? || user['password'] != password  # Check if user found and password matches
        status 401 # Unauthorized
        content_type :json
        return { error: 'Invalid email or password.' }.to_json
    end
  
    session[:user_id] = user['id'] # Save their user_id in the session for future requests
    user_hash = user.dup
    user_hash.delete('password') # Remove password before returning the user details
    content_type :json
    user_hash.to_json
end

# Debug route to see all users (including passwords)
get '/debug/users' do
    content_type :json
    User.all.map(&:to_h).to_json
end

# Route: to update current user's password
put '/users' do
    user_id = session[:user_id] # Make sure the user is logged in
    if user_id.nil? 
        status 401 # Unauthorized
        content_type :json
        return { error: 'Not logged in.' }.to_json
    end 

    new_password = params['password'] # Get new password from params

    if new_password.nil? || new_password.strip.empty? # validate new password
        status 400
        content_type :json
        return { error: 'Missing new password' }.to_json
    end

    updated_user = User.update(user_id, 'password', new_password)  # Update password in DB
    if updated_user.nil?
        status 404 # Not found
        content_type :json
        return { error: 'User not found.' }.to_json
    end

    user_hash = updated_user.to_h 
    user_hash.delete('password') # Remove password before returning
    content_type :json
    user_hash.to_json
end

#Route to delete / sigh=n_out current user
delete '/sign_out' do
    if session[:user_id].nil? # Make sure the user is logged in
        status 401 # Unauthorized
        return { error: 'Not logged in.' }.to_json
    end
  
    session.delete(:user_id) # Log out (delete user_id from session)
    status 204 # No Content
    body nil # Respond with no content
end

# Route to delete current user account
delete '/users' do
    user_id = session[:user_id]
    if user_id.nil?
        status 401 # Unauthorized
        content_type :json
        return { error: 'Not logged in.' }.to_json
    end
    # Ensure the user exists (handle string vs integer session values)
    user = User.find(user_id)
    if user.nil?
        status 404 # Not found
        content_type :json
        return { error: 'User not found.' }.to_json
    end

    if User.destroy(user.id) # Destroy user in the database
        session.delete(:user_id) # Log out
        status 204 # No Content
        body nil
    else
        status 500
        content_type :json
        return { error: 'Failed to delete user.' }.to_json
    end
end

# Route: delete a user by id (DELETE /users/:id)
delete '/users/:id' do
    id = params['id']
    if id.nil? || id.to_s.strip.empty?
        status 400
        content_type :json
        return { error: 'Missing user id' }.to_json
    end

    user_id = id.to_i
    if User.destroy(user_id)
        status 204
        body nil
    else
        status 404
        content_type :json
        return { error: 'User not found.' }.to_json
    end
end