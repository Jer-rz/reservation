# Reservation App

## Overview

This is a **Ruby on Rails 8** application.  
This README provides all steps to get the project running locally on your machine.

---

## Requirements

- **Ruby version:** 3.3.3
- **Rails version:** 8.0.2.1
- **Database:** PostgreSQL

> Note: No external services, background jobs, or deployment steps are required for local development.

---

## Setup Instructions

1. **Clone the repository**

```bash
git clone https://github.com/Jer-rz/reservation.git
cd reservation
```

2. **Install dependencies**

```bash
bundle install
```

3. **Set up the database**

```bash
rails db:create
rails db:migrate
```

4. **Run the Rails server**

```bash
rails server
```

Open your browser at http://localhost:3000
.

**Running Tests**

This project uses RSpec for testing.

**Run the full test suite**

```bash
bundle exec rspec
```

**Run a specific test file**

```bash
bundle exec rspec spec/models/guest_spec.rb
```

**Run a single test example**

```bash
bundle exec rspec spec/models/guest_spec.rb:10
```
