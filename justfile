# List recipes
default:
    @just --list

# Serve the deck locally at http://localhost:8000
serve:
    python3 -m http.server 8000
