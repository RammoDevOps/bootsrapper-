#!/bin/bash

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

setup_user_configuration() {
		echo -e "${BLUE} Starting To Configure New User..${NC}"
		sleep 3
		while true; do
			read -p "Enter New Username: " NEW_USER
			sleep 3
			if [[ -z "$NEW_USER" ]]; then
				echo -e "${RED} Username Section Cannot Be Empty!${NC}"
				continue
			fi 

			if id "$NEW_USER" &> /dev/null; then
				echo -e "${RED}Error Occurred: User $NEW_USER already exists! Try Another Username.${NC}"
			else 
				break
			fi
		done

		sudo useradd -m -s /bin/bash "$NEW_USER"
		echo -e "${GREEN}User $NEW_USER Has Been Created.${NC}"

		echo "Place Your SSH Public Key: "
		read -r SSH_KEY
		if [[ -n "$SSH_KEY" ]]; then
			USER_HOME="/home/$NEW_USER"
			sudo mkdir -p "$USER_HOME/.ssh"
			echo "$SSH_KEY" | sudo tee "$USER_HOME/.ssh/authorized_keys" > /dev/null
			sudo chown -R "$NEW_USER:$NEW_USER" "$USER_HOME/.ssh"
			sudo chmod -R 700 "$USER_HOME/.ssh"
			sudo chmod -R 600 "$USER_HOME/.ssh/authorized_keys"
			echo -e "${GREEN}User SSH Key Has Been Added Succesfully.${NC}"
			sleep 3
			echo -e "${GREEN}Starting To Setup New User's Packages...${NC}"

	    else
	    	echo -e "${RED}Invalid SSH Key, Please Place Correct SSH Key!${NC}"
	    	
	    fi
}

setup_utilities() {
	echo -e "${BLUE}... Installing Utilities ...${NC}"
	sudo apt update && sudo apt install -y curl htop vim git ufw
	sleep 4
	echo -e "${GREEN}================================${NC}"
	echo -e "${GREEN}       UTILITIES INSTALLED      ${NC}"
	echo -e "${GREEN}================================${NC}"
}

setup_docker() {
	echo -e "${BLUE}... Checking Docker Engine ...${NC}"
	if ! command -v docker &> /dev/null; then
		echo -e "${BLUE}... Installing Docker Engine ...${NC}"
		sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc | cut -f1) || true
		sudo apt update
		sudo apt install ca-certificates curl
		sudo install -m 0755 -d /etc/apt/keyrings
		sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
		sudo chmod a+r /etc/apt/keyrings/docker.asc

		sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

		sudo apt update

		sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
		sudo usermod -aG docker "$NEW_USER"
		sleep 3

		echo -e "${GREEN}... Docker Engine Installed Succesfully ...${NC}"

	else
		echo -e "${RED}An Error Occured: Docker Engine Already Installed.${NC}"
		sleep 3 
		echo -e "${BLUE}Cancelling Docker Engine Setup Step...${NC}"
        
	fi
}


setup_firewall_ufw() {
	echo "${BLUE}... Setup Firewall ...${NC}"
	sudo ufw allow 22/tcp
	sudo ufw allow 80/tcp
	sudo ufw allow 443/tcp
	sudo ufw --force enable
}


main() {
	clear
	echo -e "${BLUE}=====================================${NC}"
	echo -e "${BLUE}  BEGINNING OF SERVER PROVISIONING   ${NC}"
	echo -e "${BLUE}=====================================${NC}"


	setup_user_configuration
	setup_utilities
	setup_docker
	setup_firewall_ufw



	echo -e "${GREEN}==========================================${NC}"
	echo -e "${GREEN}           CONFIGURATION DONE!            ${NC}"
	echo -e "${GREEN}==========================================${NC}"
	echo -e "Summary Of Installed Tools: "
	sleep 2

	echo -n "Git:    "; git --version || echo "Git Not Installed"
	echo -n "Docker:   "; docker --version || echo "Docker Not Installed"
	echo -n "User:    "; id $NEW_USER || echo "User Not Created Yet"
}


main