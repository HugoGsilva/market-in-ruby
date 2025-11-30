#!/bin/bash
# Test login endpoint
curl -s -X POST http://localhost:3000/api/v1/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"auth":{"email":"admin@indiegamestore.com","password":"admin123"}}'
echo
