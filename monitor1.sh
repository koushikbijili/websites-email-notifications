#!/bin/bash

#############################################
#               CONFIG
#############################################

TO_EMAIL="koushikbijili48@gmail.com"
WEBSITE_LIST="/home/ubuntu/monitoring/websites.txt"

mkdir -p /home/ubuntu/monitoring
touch "$WEBSITE_LIST"


#############################################
#      READ WEBSITES.TXT CLEANLY
#############################################

# Read non-empty, non-comment lines
mapfile -t raw_list < <(grep -vE '^\s*$|^#' "$WEBSITE_LIST")

# Remove duplicate website entries
mapfile -t raw_list < <(printf "%s\n" "${raw_list[@]}" | awk -F= '!seen[$1]++')

# AUTO FIX → if line has no '=', add '='
for i in "${!raw_list[@]}"; do
    if [[ "${raw_list[$i]}" != *"="* ]]; then
        raw_list[$i]="${raw_list[$i]}="
        # Update the file
        echo "${raw_list[$i]}" >> /tmp/websites_fixed.tmp
    else
        echo "${raw_list[$i]}" >> /tmp/websites_fixed.tmp
    fi
done

# Replace original file with fixed version
mv /tmp/websites_fixed.tmp "$WEBSITE_LIST"


#############################################
#      EXTRACT WEBSITE + SERVER
#############################################

mapfile -t raw_list < <(grep -vE '^\s*$|^#' "$WEBSITE_LIST")

websites=()
servers=()

for line in "${raw_list[@]}"; do
    site="${line%%=*}"
    server="${line#*=}"

    websites+=("$site")
    servers+=("$server")
done


#############################################
#        CHECK WEBSITES
#############################################

ROWS=""

for index in "${!websites[@]}"; do

    site="${websites[$index]}"
    PROD_SERVER="${servers[$index]}"

    # Ask only if missing
    if [ -z "$PROD_SERVER" ]; then

        read -p "Enter production server name for $site: " newname

        PROD_SERVER="$newname"

        # Update file safely
        sed -i "s|$site=|$site=$newname|" "$WEBSITE_LIST"
    fi

    # CURL CHECK
    status_code=$(curl -A \
"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36" \
    -L --connect-timeout 10 --max-time 15 \
    -o /dev/null -s -w "%{http_code}" "$site")


    ######## TERMINAL OUTPUT ########
    if [ "$status_code" -eq 200 ]; then
        echo "$site is UP — Server: $PROD_SERVER"
    else
        echo "$site is DOWN — Server: $PROD_SERVER"
    fi

    ######## HTML OUTPUT ########
    if [ "$status_code" -eq 200 ]; then
        ROWS+="<tr style='background:#e8ffe8;'>
                   <td><a href='$site'>$site</a></td>
                   <td style='color:green;font-weight:bold;'>✔ UP</td>
                   <td>$PROD_SERVER</td>
               </tr>"
    else
        ROWS+="<tr style='background:#ffe5e5;'>
                   <td><a href='$site'>$site</a></td>
                   <td style='color:red;font-weight:bold;'>✖ DOWN ($status_code)</td>
                   <td>$PROD_SERVER</td>
               </tr>"
    fi

done


#############################################
#              SEND EMAIL
#############################################

HTML=$(cat template.html)
TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

HTML="${HTML/__TIMESTAMP__/$TIMESTAMP}"
HTML="${HTML/__ROWS__/$ROWS}"

echo "$HTML" | mail -a "Content-Type: text/html" \
    -s "Server Status Report" "$TO_EMAIL"

echo "Email sent successfully!"
