#!/usr/bin/env python3
"""
Create or recreate a Supabase admin user and insert admin role record.

Usage:
  SUPABASE_URL="https://xyz.supabase.co" \
  SUPABASE_SERVICE_ROLE_KEY="<key>" \
  python3 tools/create_admin.py

Or with args:
  python3 tools/create_admin.py \
    --supabase-url "https://xyz.supabase.co" \
    --service-role-key "<key>" \
    --email "admin@ikcu.com" \
    --password "Parola123!"
"""

import argparse
import json
import os
import sys
from typing import Dict, Optional

import requests


def get_env_or_arg(env_name: str, arg_value: Optional[str], prompt: str) -> str:
    """Get value from env, arg, or user input."""
    if arg_value:
        return arg_value
    val = os.environ.get(env_name)
    if val:
        return val
    return input(f"{prompt}: ").strip()


def delete_existing_user(supabase_url: str, service_key: str, email: str) -> None:
    """Delete existing user by email (if exists) using admin API."""
    # First, get user by email
    url = supabase_url.rstrip("/") + "/auth/v1/admin/users"
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "Content-Type": "application/json",
    }
    
    # List users and find by email (limitation: no direct filter by email in admin API)
    # So we'll just try to create and handle the conflict
    # Alternative: ignore duplicate, backend will reject or we delete via SQL
    pass


def create_auth_user(supabase_url: str, service_key: str, email: str, password: str) -> str:
    """Create a new Supabase Auth user with email_confirm=True."""
    url = supabase_url.rstrip("/") + "/auth/v1/admin/users"
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "Content-Type": "application/json",
    }
    body = {
        "email": email,
        "password": password,
        "email_confirm": True,  # Mark as verified so they can login immediately
    }
    
    r = requests.post(url, headers=headers, json=body)
    
    if r.status_code == 409:
        # User already exists; try to list and find, or delete first
        print(f"User {email} already exists. Attempting to update password...")
        # Get user ID by listing (this is a workaround; ideally use search by email)
        # For now, we'll raise and ask user to manually delete or use different email
        raise RuntimeError(
            f"User {email} already exists in Supabase. "
            "Please delete it manually in Supabase Console > Authentication > Users, "
            "then re-run this script."
        )
    
    if r.status_code >= 400:
        print(f"Error creating user: {r.status_code} {r.text}")
        r.raise_for_status()
    
    data = r.json()
    user_id = data.get("id")
    if not user_id:
        raise ValueError(f"No user ID returned: {data}")
    
    print(f"✓ Created auth user: {email} (ID: {user_id})")
    return user_id


def insert_admin_role(supabase_url: str, service_key: str, user_id: str) -> None:
    """Insert admin role record into public.admins table."""
    url = supabase_url.rstrip("/") + "/rest/v1/admins"
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "Content-Type": "application/json",
        "Prefer": "return=representation",
    }
    body = {
        "user_id": user_id,
        "role": "admin",
    }
    
    r = requests.post(url, headers=headers, json=body)
    
    if r.status_code >= 400:
        print(f"Error inserting admin role: {r.status_code} {r.text}")
        r.raise_for_status()
    
    data = r.json()
    print(f"✓ Inserted admin role: {json.dumps(data, indent=2)}")


def main():
    parser = argparse.ArgumentParser(
        description="Create Supabase admin user and admin role"
    )
    parser.add_argument(
        "--supabase-url",
        help="Supabase project URL",
    )
    parser.add_argument(
        "--service-role-key",
        help="Supabase service_role key",
    )
    parser.add_argument(
        "--email",
        default="admin@ikcu.com",
        help="Admin email (default: admin@ikcu.com)",
    )
    parser.add_argument(
        "--password",
        default="Parola123!",
        help="Admin password (default: Parola123!)",
    )
    args = parser.parse_args()

    supabase_url = get_env_or_arg(
        "SUPABASE_URL", args.supabase_url, "Supabase URL"
    )
    service_key = get_env_or_arg(
        "SUPABASE_SERVICE_ROLE_KEY", args.service_role_key, "Service role key"
    )

    if not supabase_url or not service_key:
        print("Error: Supabase URL and service_role key are required.")
        sys.exit(1)

    email = args.email
    password = args.password

    print(f"\n--- Creating Admin User ---")
    print(f"Email:    {email}")
    print(f"Password: {password}")
    print(f"URL:      {supabase_url}\n")

    try:
        user_id = create_auth_user(supabase_url, service_key, email, password)
        insert_admin_role(supabase_url, service_key, user_id)
        print(f"\n✓ Admin user created successfully!")
        print(f"  You can now login with:")
        print(f"    Email: {email}")
        print(f"    Password: {password}")
        print(f"  You will be redirected to AdminPage on login.\n")
    except Exception as e:
        print(f"\n✗ Error: {e}\n", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
