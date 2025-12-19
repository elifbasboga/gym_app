#!/usr/bin/env python3
"""
Create Supabase Auth users for rows in `members` table that lack an `owner`.

This script uses the Supabase Admin REST API and the PostgREST endpoint
with the project's `service_role` key. It will:
 - fetch members with `owner IS NULL` and a non-null `email`
 - create an Auth user for each member via the Admin API
 - update the corresponding `members.owner` column with the new user id
 - print a CSV mapping of email,password,user_id

USAGE:
  SUPABASE_URL="https://your-project.supabase.co" \
  SUPABASE_SERVICE_ROLE_KEY="<service_role_key>" \
  python3 tools/create_supabase_users.py

Security:
 - Keep your `service_role` key secret. Do NOT commit it to source control.
 - Running this script grants it the ability to create users and modify DB rows.
"""
import argparse
import getpass
import json
import os
import secrets
import string
import sys
from typing import Dict, List

import requests


def get_env_or_arg(env_name: str, arg_value: str, prompt: str) -> str:
    if arg_value:
        return arg_value
    val = os.environ.get(env_name)
    if val:
        return val
    return input(f"{prompt}: ")


def random_password(length: int = 12) -> str:
    alphabet = string.ascii_letters + string.digits + "!@#$%^&*()-_"
    return "".join(secrets.choice(alphabet) for _ in range(length))


def fetch_members(supabase_url: str, service_key: str) -> List[Dict]:
    rest = supabase_url.rstrip("/") + "/rest/v1/members"
    # Filter: owner IS NULL and email IS NOT NULL
    params = {"owner": "is.null", "email": "not.is.null", "select": "*"}
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
    }
    r = requests.get(rest, params=params, headers=headers)
    r.raise_for_status()
    return r.json()


def create_auth_user(supabase_url: str, service_key: str, email: str, password: str) -> Dict:
    url = supabase_url.rstrip("/") + "/auth/v1/admin/users"
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "Content-Type": "application/json",
    }
    body = {"email": email, "password": password, "email_confirm": True}
    r = requests.post(url, headers=headers, json=body)
    r.raise_for_status()
    return r.json()


def update_member_owner(supabase_url: str, service_key: str, member_id: int, user_id: str) -> None:
    url = supabase_url.rstrip("/") + "/rest/v1/members?id=eq." + str(member_id)
    headers = {
        "apikey": service_key,
        "Authorization": f"Bearer {service_key}",
        "Content-Type": "application/json",
        # Ask PostgREST to return the updated row (not necessary, but handy)
        "Prefer": "return=representation",
    }
    body = {"owner": user_id}
    r = requests.patch(url, headers=headers, json=body)
    r.raise_for_status()


def main():
    parser = argparse.ArgumentParser(description="Create Supabase Auth users for members")
    parser.add_argument("--supabase-url", help="Supabase project URL (e.g. https://xyz.supabase.co)")
    parser.add_argument("--service-role-key", help="Supabase service_role key")
    parser.add_argument("--password", help="Use this password for all created users (optional)")
    parser.add_argument("--random-length", type=int, default=12, help="Length of generated passwords")
    args = parser.parse_args()

    supabase_url = get_env_or_arg("SUPABASE_URL", args.supabase_url, "Supabase URL")
    service_key = get_env_or_arg("SUPABASE_SERVICE_ROLE_KEY", args.service_role_key, "Service role key")

    if not supabase_url or not service_key:
        print("Supabase URL and service_role key are required.")
        sys.exit(1)

    members = fetch_members(supabase_url, service_key)
    if not members:
        print("No members found with owner IS NULL and email NOT NULL. Nothing to do.")
        return

    print("email,password,user_id")
    for m in members:
        email = m.get("email")
        if not email:
            continue
        if args.password:
            pw = args.password
        else:
            pw = random_password(args.random_length)
        try:
            user = create_auth_user(supabase_url, service_key, email, pw)
        except requests.HTTPError as e:
            print(f"# ERROR creating user for {email}: {e} - {e.response.text}", file=sys.stderr)
            continue
        user_id = user.get("id")
        try:
            update_member_owner(supabase_url, service_key, m["id"], user_id)
        except requests.HTTPError as e:
            print(f"# ERROR updating member.owner for {email}: {e} - {e.response.text}", file=sys.stderr)
            # still print mapping so admin can fix later
        print(f"{email},{pw},{user_id}")


if __name__ == "__main__":
    main()
