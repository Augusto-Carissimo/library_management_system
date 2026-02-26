# Deployment:
```bash
git clone git@github.com:Augusto-Carissimo/library_management_system.git

cd library_management_system

# Add env vars
cat > .env << EOF
POSTGRES_DB=db
POSTGRES_USER=user
POSTGRES_PASSWORD:password
POSTGRES_HOST=host
EOF
```
```bash
# Start services
docker compose up --build -d
```
```bash
# Run tests
docker compose exec api bundle exec rspec
```



# Visit:
http://localhost:4000/

## Login users:
### Librarian:
- librarian@example.com
- pass123

### member:
- member1@example.com
- pass123


# Stop deployment
```bash
# Stop services
docker compose down
```