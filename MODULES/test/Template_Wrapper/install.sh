#!/bin/bash

####################################################
### AGNoStep agnostep-wrappers
### (c) 2026 Patrick Cardona
###
### Thanks for the GNUstep Developers Community
### This is Free and Open Source software.
### Read License in the root directory.
####################################################

################################
### Install ...
################################

################################
### VARS
SPIN='/-\|'
FIND="YES"
SCRIPTS=../../../SCRIPTS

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

### RPI case?
RPI=1
is_hw_rpi
if [ $RPI -eq 0 ];then
 	echo "RPI case..."
 	# echo "rpi-..." >> ${DEBS}
fi

if [ -n "${DEBS}" ];then
    install_deps ${DEBS}
fi

sleep 2;clear

### Install the Wrapper
clear

STR="Purge old release";
subtitulo

pushd . >/dev/null
remove_ifx_app ${APPNAME}
popd >/dev/null
stop

sleep 2
clear
STR="Installing the Wrapper ${APPNAME}"
subtitulo

pushd . >/dev/null
cd SRC || exit 1
INSTALL_DIR=$(gnustep-config --variable=GNUSTEP_LOCAL_APPS)
sudo cp -a ${APPNAME}.app ${INSTALL_DIR}/
check $APPNAME
popd >/dev/null
stop

info "All was done for ${APPNAME}."
sleep 2
stop
