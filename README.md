# Setup

1. Add .env file for backend
```dotenv
NEST_PORT=3000

# DB config
DB_HOST=localhost
DB_PORT=3306
DB_USER={DB_USERNAME}
DB_PASSWORD={DB_PASSWORD}
DB_NAME=pharmacy_management

# JWT config
JWT_SECRET={random 128-bit string}
JWT_EXPIRES_IN=1h
```

2. Run "npm i" for both backend and frontend after pulling from github
