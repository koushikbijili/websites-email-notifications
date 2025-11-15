#!/bin/bash

# Email to send report
TO_EMAIL="koushikbijili48@gmail.com"

# List of websites to monitor
websites=(
    "https://google.com"
    "https://koushikbijili.site"
    "https://github.com"
    "https://amazon.com"
    "https://koushikbijili01.com"
)

# File to store production server names
SERVER_FILE="/home/ubuntu/monitoring/server_map.txt"

# Create directory if missing
mkdir -p /home/ubuntu/monitoring

# Create file if missing
if [ ! -f "$SERVER_FILE" ]; then
    touch "$SERVER_FILE"
fi

# Check and read production server name
get_server_name_for() {
    website="$1"

    # Search server map for an exact match
    saved_name=$(grep "^$website=" "$SERVER_FILE" | cut -d'=' -f2)

    # If name not found
    if [ -z "$saved_name" ]; then
        read -p "Enter production server name for $site : " name

        echo "$website=$name" >> "$SERVER_FILE"
        saved_name="$name"
    fi

    # Return ONLY the server name
    echo "$saved_name"
}

# Check websites and build HTML rows
ROWS=""

for site in "${websites[@]}"; do

    PROD_SERVER=$(get_server_name_for "$site")

    status_code=$(curl -A "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/109.0 Safari/537.36" \
-L --connect-timeout 5 --max-time 8 -o /dev/null -s -w "%{http_code}" "$site")


    # TERMINAL OUTPUT
    if [ "$status_code" -eq 200 ]; then
        echo "$site is UP and running on $PROD_SERVER server"
    else
        echo "$site is DOWN — check $PROD_SERVER server"
    fi

    # HTML TABLE ROWS
    if [ "$status_code" -eq 200 ]; then
    ROWS+="<tr class='up'>
               <td><a href='$site'>$site</a></td>
               <td>✔ UP</td>
               <td>$PROD_SERVER</td>
            </tr>"
else
    ROWS+="<tr class='down'>
               <td><a href='$site'>$site</a></td>
               <td>✖ DOWN ($status_code)</td>
               <td>$PROD_SERVER</td>
            </tr>"
fi


done

# Build final HTML and send email
HTML=$(cat template.html)

TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

HTML="${HTML/__TIMESTAMP__/$TIMESTAMP}"
HTML="${HTML/__ROWS__/$ROWS}"

# Send email
echo "$HTML" | mail -a "Content-Type: text/html" \
    -s "Server Status Report" "$TO_EMAIL"

echo "Email sent successfully!"
