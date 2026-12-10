# WYZEN CYBER OPS Desktop Agent

A read-only, dependency-free Python 3 command-line companion for a computer you own or are explicitly authorized to inspect.

## Run

    python3 wyzen_cyber_agent.py inventory
    python3 wyzen_cyber_agent.py hash ./file-to-check.bin

On Windows, use:

    py wyzen_cyber_agent.py inventory
    py wyzen_cyber_agent.py hash C:\\path\\to\\file.bin

## What it does
- Reports local hostname, operating system, Python version and locally resolved addresses.
- Lists listening TCP sockets using local OS facilities where available.
- Calculates SHA-256 and file size for a file explicitly selected by the operator.
- Prints machine-readable JSON.

## Safety
- It does not connect to remote computers, scan networks, change settings, kill processes, or collect file contents.
- Listening-socket details are local inventory, not proof of vulnerability.
- Run only on computers you own or are authorized to administer.
