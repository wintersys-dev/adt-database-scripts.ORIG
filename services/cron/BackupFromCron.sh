#!/bin/sh
#: Name:        BackupFromCron.sh
#: Purpose:     Cron-triggered database backup orchestrator for database nodes.
#: Author:      Peter Winter
#: Date:        30/11/2026
#: Version:     1.0
#:
#: Usage:       BackupFromCron.sh <periodicity> [max_archives]
#:              BackupFromCron.sh [-h|--help]
#:
#: Parameters:
#:   $1         [Required] Backup periodicity tier (e.g. "hourly", "daily", "weekly", "monthly")
#:   $2         [Optional] Maximum number of rotated archives to retain in datastore (defaults to 5)
#:
#: Environment:
#:   HOME       Root directory of the server deployment toolkit
#:
#: Dependencies:
#:   - ${HOME}/services/database/Backup.sh
#:   - External binaries: hostname, echo, grep, cut
#:
#: Exit Codes:
#:   0          Database backup completed cleanly, or skipped on non-database node
#:   1          Missing HOME environment, missing periodicity argument, or backup execution failure
###################################################################################
# License Agreement:
# This file is part of The Wintersys Agile Deployment Toolkit.
# The Agile Deployment Toolkit is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
# The Agile Deployment Toolkit is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
# You should have received a copy of the GNU General Public License
# along with The Agile Deployment Toolkit.  If not, see <http://gnu.org>.
####################################################################################

# Exit immediately if any command exits with a non-zero status
#set -x
set -e

# Render self-extracting help documentation when -h or --help is supplied
if [ "${1}" = "-h" ] || [ "${1}" = "--help" ]
then
        /usr/bin/grep '^#:' "$0" | /usr/bin/cut -c 4-
        exit 0
fi

# Restrict execution strictly to database nodes (db-*)
case "$(/usr/bin/hostname)" in
        db-*)
                ;;
        *)
                exit 0
                ;;
esac

# Verify that HOME is set in the cron execution environment
if [ -z "${HOME}" ] || [ ! -d "${HOME}" ]
then
        /bin/echo "Error: HOME environment variable is unset or invalid." >&2
        exit 1
fi

# Validate that the required backup periodicity argument was provided
if [ -z "${1}" ]
then
        /bin/echo "Error: Backup periodicity argument is required." >&2
        /bin/echo "Usage: $0 <periodicity> [max_archives]" >&2
        exit 1
fi

periodicity="${1}"
max_archives="${2:-5}"

backup_script="${HOME}/application/backup/Backup.sh"
if [ ! -x "${backup_script}" ]
then
        /bin/echo "Error: Database backup script missing or not executable at ${backup_script}" >&2
        exit 1
fi

set +e
"${backup_script}" "${periodicity}" "none" "${max_archives}"
backup_exit_code="$?"
set -e

if [ "${backup_exit_code}" -ne 0 ]
then
        /bin/echo "Error: Database Backup.sh failed with exit code ${backup_exit_code}." >&2
        exit 1
fi

exit 0


