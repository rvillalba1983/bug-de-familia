import json

with open("data/world/species.json", "r", encoding="utf-8") as f:
    species = json.load(f)

print("Especies y rivales:")
for sid, s in species.items():
    print(f"  {sid} -> rival: {s.get('rival')}")

# Facciones (rivales)
rivals = {}
for sid, s in species.items():
    rival = s.get("rival")
    if rival:
        if rival not in rivals:
            rivals[rival] = []
        rivals[rival].append(sid)

print("\nFacciones (grupos rivales):")
for r, members in rivals.items():
    print(f"  Facción {r}: {members}")
