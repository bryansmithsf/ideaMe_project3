#ideaMe
**by Bryan Smith**

**Project Site**
[idea-me.herokuapp.com](http://idea-me.herokuapp.com)

### Inspiration
When I was tasked with coming up for an idea for my final WDI project I could not think of anything! Rather than letting my lack of an idea stop me I decided to turn my lack of an idea into my idea! I created a website where people can come and share ideas they have with the world to inspire others. Keep on scrolling to learn more about the app and what it does.

![alt tag](https://github.com/Smicl11/ideaMe_project3/blob/master/main.png)

### Technologies
- Ruby 4.0 / Ruby on Rails 8.1
- Hotwire (Turbo + Stimulus) with import maps and the Propshaft asset pipeline
- Bootstrap 5.3 and Bootstrap Icons
- PostgreSQL database

![alt tag](https://github.com/Smicl11/ideaMe_project3/blob/master/idea-index.png)

### Setup
Requirements: Ruby 4.0.10 (see `.ruby-version`) and PostgreSQL.

- Clone or download this repo
- Run `bin/setup` (installs gems, creates and migrates the database, then starts the server)
  - or step by step: `bundle install`, `bin/rails db:prepare`, `bin/dev`
- Visit http://localhost:3000 and enjoy!
- Run the test suite with `bin/rails test`

In production, set `SECRET_KEY_BASE` and `DATABASE_URL` in the environment.

![alt tag](https://github.com/Smicl11/ideaMe_project3/blob/master/signup.png)

### Additional Gems
- gem 'simple_form'
- gem 'acts_as_votable'
- gem 'acts_as_commentable_with_threading'

![alt tag](https://github.com/Smicl11/ideaMe_project3/blob/master/idea-show.png)

#### User Story
- User starts on splash page with jumbotron asking if they are looking for inspiration, user attention brought to login/signup

- If user is logged in the button becomes a create idea button

- Navbar allows quick access to the users profile, exploring posted ides or logging in/out

- As the user scrolls down the page they will see all of the ideas submitted to the site.

- A user cannot see idea details, comments, or vote on an idea unless they're logged in.

- Profile has a picture of user, user info and ideas they have submitted.

- From the profile page, user can create a new idea, delete or edit their profile

- Graceful fail on all validations, to guide user.

![alt tag](https://github.com/Smicl11/ideaMe_project3/blob/master/login.png)

![alt tag](https://github.com/Smicl11/ideaMe_project3/blob/master/profile.png)

#### Relationship Model
![alt tag](https://raw.githubusercontent.com/Smicl11/ideaMe_project3/master/erd.png)
