#!/bin/bash

####################################################
### AGNoStep agnostep-applications
### (c) 2026 Patrick Cardona
###
### Thanks for the GNUstep Developers Community
### This is Free and Open Source software.
### Read License in the root directory.
####################################################

################################
### Install Updater
################################

################################
### VARS
SPIN='/-\|'
FIND="YES"
SCRIPTS=../../../SCRIPTS
DEST_BIN=/usr/local/bin
SCRIPT=upgrade_unit.sh
TEMPFILE=$(mktemp /tmp/agno-XXXXX)
trap "rm $TEMPFILE" EXIT
. /etc/os-release
CRON_TEMPLATE="${ID}_root_crontab.txt"

if [ ! -d ${SCRIPTS} ];then
    echo -e "Bad path: main SCRIPTS folder was not found.\n"
    exit 1
fi

################################
### You must be superuser to install
sudo -v

### Dependencies
#################################
. ./DEPS.ini
if [ "$RENAISSANCE" == "YES" ];then
    check_renaissance
fi

if [ -n "${DEBS}" ];then
    install_deps ${DEBS}
fi

sleep 2;clear

### Build and Install the GNUstep app
clear

echo -e "\nDebug status: $DEBUG"
sleep 1

STR="Purge old release";
subtitulo

pushd . >/dev/null
remove_ifx_app ${APPNAME}
popd >/dev/null
stop

sleep 2
clear
STR="Building and installing ${APP}"
subtitulo

pushd . >/dev/null
cd build/${REPO} || exit 1

STR="Tools...";subtitulo

printf "TOOLS - (1) Installing the script to perform updates in the background...\n"

pushd . >/dev/null
cd SCRIPTS || exit 1
sudo cp --verbose $SCRIPT ${DEST_BIN}/
### we make it executable
sudo chmod +x ${DEST_BIN}/$SCRIPT
### We set with setuid to permit background execution
sudo chmod u+s ${DEST_BIN}/$SCRIPT
popd >/dev/null
stop

printf "TOOLS - (2) Setting root's crontab...\n"

pushd . >/dev/null
cd SU_CRONTAB || exit 1
sudo crontab -u root -l > $TEMPFILE
grep "apt --update" $TEMPFILE >/dev/null
if [ $? -ne 0 ];then
	if [ -f ${CRON_TEMPLATE} ];then
    	sudo crontab -u root ${CRON_TEMPLATE}
    else
    	alert "The template ${CRON_TEMPLATE} was not found."
    	exit 1
    fi
fi
popd >/dev/null
stop

### Building and installing main app
STR="Main app - ${APPNAME}";subtitulo

_build || exit 1

popd >/dev/null
stop

info "All was done for ${APPNAME}."
sleep 2
stop
