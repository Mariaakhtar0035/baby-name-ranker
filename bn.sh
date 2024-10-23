#!/bin/bash

# Function to display the usage message
usage() {
    echo "Usage: bn <year> <assigned gender: f|F|m|M|b|B>" >&2
}

# Function to display the help text
help() {
    echo "bn Utility"
    echo "A utility to search baby names by year and gender using U.S. Social Security data."
    echo
    echo "Usage:"
    echo "  bn <year> <assigned gender: f|F|m|M|b|B>"
    echo
    echo "Arguments:"
    echo "  <year>            The year to search for (four-digit integer)"
    echo "  <assigned gender> The assigned gender to search for (f, m, or both)"
    echo
    echo "Options:"
    echo "  --help            Display this help message"
}

# Function to rank names
rank() {
    local name=$1
    local year=$2
    local gender=$3
    local gender_text=$4
    local file="us_baby_names/yob$year.txt"

    # Check if the file for the year exists
    if [[ ! -f "$file" ]]; then
        echo "No data for $year" >&2
        exit 4
    fi

    total_names_number=$(ggrep -P -ci ",$gender," "$file")
    total_names_list=$(ggrep -P -i ",$gender," "$file")
    grep_result=$(echo "$total_names_list" | ggrep -P -n -i "$name,$gender")
    

    if [[ -n "$grep_result" ]]; then
        rank=$(echo "$grep_result" | head -n 1 | cut -d ':' -f 1)
        echo "$name ranked $rank out of $total_names_number $gender_text names."
    else
        echo "$name not found among $gender_text names."
    fi
}

# Handle command-line arguments
if [[ $1 = "--help" ]]; then
    help
    exit 0
fi

if [[ $# -ne 2 ]]; then
    usage
    exit 1
elif ! [[ $1 =~ ^[0-9]{4}$ ]]; then
    echo "Badly formatted year: $1" >&2
    usage
    exit 2
elif ! [[ $2 =~ ^[fFmMbB]$ ]]; then
    echo "Badly formatted assigned gender: $2" >&2
    usage
    exit 2
fi

year=$1
gender=$2

while read -r line; do

    # Split the line into an array based on spaces
    read -a names <<< "$line"

    for name in "${names[@]}"; do
        # Check if the name is alphabetic
        if ! [[ "$name" =~ ^[a-zA-Z]+$ ]]; then
            echo "Badly formatted name: $name" >&2
            exit 3
        fi

        # Get the ranking
        if [[ "$gender" =~ [mM] ]]; then
            rank "$name" "$year" "M" "male"
        elif [[ "$gender" =~ [fF] ]]; then
            rank "$name" "$year" "F" "Female"
        elif [[ "$gender" =~ [bB] ]]; then
            rank "$name" "$year" "M" "male"
            rank "$name" "$year" "F" "Female"
        fi
    done
done
