#!/bin/bash
# A utility to search baby names by year and gender using U.S. Social Security data.
# Maria Akhtar, McMaster University, 2024

###########################
# Display usage message
# Globals: None
# Arguments: None
# Outputs: Usage information on stderr
# Returns: N.A.
###########################
usage() {
    echo "Usage: bn <year> <assigned gender: f|F|m|M|b|B>" >&2
}

###########################
# Display help text
# Globals: None
# Arguments: None
# Outputs: Help information on stdout
# Returns: N.A.
###########################
help() {
    echo "bn Utility"
    echo "A utility to search baby names by year and gender using U.S. Social Security data."
    echo
    echo "Usage:"
    echo "  bn <year> <assigned gender: f|F|m|M|b|B>"
    echo
    echo "Arguments:"
    echo "  <year>            The year to search for (four-digit integer)."
    echo "  <gender>          The assigned gender to search for (f, m, or b for both)."
    echo
    echo "Options:"
    echo "  --help            Display this help message."
    echo
    echo "Examples:"
    echo "  bn 1969 M         Displays names for males in 1969."
    echo "  bn 2000 F         Displays names for females in 2000."
    echo "  bn 1969 b         Displays names for both genders in 1969."
    echo
    echo "If no options are provided, or if an invalid option is used, this usage information will be shown."
}

###########################
# Rank a name based on year and gender
# Globals: None
# Arguments: 
#   $1 = name to rank
#   $2 = year to search
#   $3 = gender to search (F|M|B)
#   $4 = gender in text form (female|male)
#   $5 = path to year file 
# Outputs: Rank and status of the name on stdout
# Returns: N.A.
###########################
rank() {
    local name=$1
    local year=$2
    local gender=$3
    local gender_text=$4
    local file=$5


    # Count total names matching the specified gender
    total_names_number=$(grep -P -i ",$gender," "$file" | wc -l | xargs)
    total_names_list=$(grep -P -i ",$gender," "$file")

    grep_result=$(echo "$total_names_list" | grep -P -n -i "$name,$gender")
    

    # Extract rank and format output
    if [[ -n "$grep_result" ]]; then
        rank=$(echo "$grep_result" | head -n 1 | grep -P -o '^[0-9]*')
        echo "$year: $name ranked $rank out of $total_names_number $gender_text names."
    else
        echo "$name not found among $gender_text names."
    fi
}


# Main script 

# Check for help argument
if [[ $1 = "--help" ]]; then
    help
    exit 0
fi

# Check if there are at least 2 arguments
if [[ $# -ne 2 ]]; then
    usage
    exit 1

# Validate year format
elif ! [[ $1 =~ ^[0-9]{4}$ ]]; then
    echo "Badly formatted year: $1" >&2
    usage
    exit 2

# Validate assigned gender format
elif ! [[ $2 =~ ^[fFmMbB]$ ]]; then
    echo "Badly formatted assigned gender: $2" >&2
    usage
    exit 2
fi


year=$1
gender=$2
file="us_baby_names/yob$year.txt"

    # Check if the file for the year exists
    if [[ ! -f "$file" ]]; then
        echo "No data for $year." >&2
        exit 4
    fi

# Read names from input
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
            rank "$name" "$year" "M" "male" "$file"
        elif [[ "$gender" =~ [fF] ]]; then 
            rank "$name" "$year" "F" "female" "$file"
        elif [[ "$gender" =~ [bB] ]]; then
            rank "$name" "$year" "M" "male" "$file"
            rank "$name" "$year" "F" "female" "$file"
        fi
    done
done
