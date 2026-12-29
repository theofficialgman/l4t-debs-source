#!/bin/bash
# Copyright (c) 2019, NVIDIA CORPORATION.  All rights reserved.
#
# NVIDIA CORPORATION and its licensors retain all intellectual property
# and proprietary rights in and to this software, related documentation
# and any modifications thereto.  Any use, reproduction, disclosure or
# distribution of this software and related documentation without an express
# license agreement from NVIDIA CORPORATION is strictly prohibited.

# This script runs on target post installation of nvidia-weston debian package.
grep "weston-launch" "/etc/group" > /dev/null
if [ $? -eq 1 ]; then
	# create system group
	groupadd -r "weston-launch"
fi
