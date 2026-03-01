from datetime import date, timedelta
import os

import requests
from dotenv import load_dotenv


def fetch_collection(token: str, endpoint: str, params: dict[str, str]) -> dict:
    url = f"https://api.ouraring.com/v2/usercollection/{endpoint}"
    headers = {"Authorization": f"Bearer {token}"}
    response = requests.request("GET", url, headers=headers, params=params, timeout=30)
    response.raise_for_status()
    return response.json()


def scores_by_day(payload: dict) -> dict[str, int]:
    out: dict[str, int] = {}
    for row in payload.get("data", []):
        day = row.get("day")
        score = row.get("score")
        if isinstance(day, str) and isinstance(score, int):
            out[day] = score
    return out


def main() -> None:
    load_dotenv()
    token = os.getenv("OURA_API_TOKEN")
    if not token:
        raise SystemExit("Missing OURA_API_TOKEN. Add it to .env")

    end_date = date.today()
    start_date = end_date - timedelta(days=6)

    params = {
        "start_date": start_date.isoformat(),
        "end_date": end_date.isoformat(),
    }

    readiness_payload = fetch_collection(token, "daily_readiness", params)
    sleep_payload = fetch_collection(token, "daily_sleep", params)

    readiness = scores_by_day(readiness_payload)
    sleep = scores_by_day(sleep_payload)
    all_days = sorted(set(readiness) | set(sleep))

    print(f"{'date':<12} {'readiness_score':>16} {'sleep_score':>12}")
    for day in all_days:
        readiness_score = readiness.get(day, "")
        sleep_score = sleep.get(day, "")
        print(f"{day:<12} {str(readiness_score):>16} {str(sleep_score):>12}")


if __name__ == "__main__":
    main()
