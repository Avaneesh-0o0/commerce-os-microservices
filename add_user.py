import requests
import json

# 1. Get Admin Token
token_url = "http://localhost:8443/realms/master/protocol/openid-connect/token"
data = {
    "client_id": "admin-cli",
    "username": "admin",
    "password": "admin",
    "grant_type": "password"
}
response = requests.post(token_url, data=data)
if response.status_code != 200:
    print("Failed to get admin token", response.text)
    exit(1)

token = response.json()["access_token"]
headers = {
    "Authorization": f"Bearer {token}",
    "Content-Type": "application/json"
}

# 2. Add User to ecom-app realm
users_url = "http://localhost:8443/admin/realms/ecom-app/users"
user_payload = {
    "username": "Avaneesh",
    "email": "avaneesh@gmail.com",
    "firstName": "Avaneesh",
    "enabled": True,
    "emailVerified": True,
    "credentials": [{
        "type": "password",
        "value": "Avaneesh@4",
        "temporary": False
    }]
}

res = requests.post(users_url, headers=headers, json=user_payload)
if res.status_code in (201, 200, 409):
    if res.status_code == 409:
        print("User already exists in Keycloak!")
    else:
        print("User created successfully in Keycloak!")
else:
    print("Failed to create user", res.status_code, res.text)
