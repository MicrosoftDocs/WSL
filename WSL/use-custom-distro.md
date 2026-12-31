---
title: Import any Linux distribution to use with WSL
description: Learn how to import any Linux distribution to use with the Windows Subsystem for Linux.
keywords: BashOnWindows, bash, wsl, windows, windows subsystem, distro, custom
ms.date: 12/30/2026
ms.topic: how-to
ms.custom: sfi-image-nochange
---

# Import any Linux distribution to use with WSL

You can use any Linux distribution inside of the Windows Subsystem for Linux (WSL), even if it is not available in the [Microsoft Store](ms-windows-store://collection?CollectionId=LinuxDistros), by importing it with a tar file.

This article shows how to import the Linux distribution, [CentOS](https://www.centos.org/), for use with WSL by obtaining its tar file using a Docker container. This process can be applied to import any Linux distribution.

## Obtain a tar file for the distribution

First you'll need to obtain a tar file that contains all the Linux binaries for the distribution.

You can obtain a tar file in a variety of ways, two of which include:

- Download a provided tar file. You can find an example for Alpine in the "**:::no-loc text="Mini Root Filesystem":::**" section of the [Alpine Linux downloads](https://alpinelinux.org/downloads/) site.
- Find a Linux distribution container and export an instance as a tar file. The example below will show this process using the [CentOS container](https://quay.io/repository/centos/centos).

### Obtaining a tar file for CentOS example

In this example, we'll use Docker inside of a WSL distribution to obtain the tar file for CentOS.

#### Prerequisites

- You must have [WSL enabled with a Linux distribution installed running WSL 2](./install-manual.md).
- You must have [Docker Desktop for Windows installed with the WSL 2 engine enabled and integration checked](https://docs.docker.com/desktop/features/wsl/). See the [Docker Desktop license agreement](https://docs.docker.com/subscription/#docker-desktop-license-agreement) for updates on the terms of use.

#### Export the tar from a container

1. Open the command line (Bash) for a Linux distribution that you've already installed from the Microsoft Store (Ubuntu in this example).

2. Ensure Docker is running:

    - If you use Docker Desktop, start it from Windows and check that your distribution is enabled under **Settings** > **Resources** > **WSL Integration**. Don't run `sudo service docker start`, as Docker Desktop doesn't install a `docker` service in your distribution.
    - If you installed Docker Engine directly inside the WSL distribution instead, start it with `sudo service docker start`.

3. Run the CentOS container inside Docker. On x64 PCs, CentOS Stream 10 requires a CPU that supports x86-64-v3 (including AVX2):

    ```bash
    docker run -t --name wsl_export quay.io/centos/centos:stream10 ls /
    ```

4. Export the container ID to a tar file on your mounted c-drive:

    ```bash
    docker export wsl_export > /mnt/c/temp/centos.tar
    ```

5. Clean up the container

   ```bash
   docker rm wsl_export
   ```

This process exports the CentOS tar file from the Docker container so that we can now import it for use locally with WSL.

## Import the tar file into WSL

Once you have a tar file ready, you can import it using the command:

```powershell
wsl.exe --import <Distro> <InstallLocation> <FileName> [Options]
Options:
    --version <Version>
    --vhd
```

All three arguments are required:

- `<Distro>`: The name to give the new distribution. You choose this name; it doesn't need to appear in the list of distributions available to install.
- `<InstallLocation>`: The folder where WSL will store the distribution's files.
- `<FileName>`: The path to the tar file to import, or to a virtual disk file if you use the `--vhd` option.

### Importing CentOS example

To import the CentOS distribution tar file into WSL:

1. Open PowerShell and ensure that you have a folder created where you'd like the distribution to be stored.

    ```PowerShell
    cd C:\temp
    mkdir E:\wslDistroStorage\CentOS
    ```

2. Use the command `wsl --import <Distro> <InstallLocation> <FileName>` to import the tar file.

    ```PowerShell
    wsl --import CentOS E:\wslDistroStorage\CentOS .\centos.tar
    ```

3. Use the command `wsl -l -v` to check which distributions you have installed.

4. Finally, use the command `wsl -d CentOS` to run your newly imported CentOS Linux distribution.

    ![Example of the above commands running in WSL](./media/run-any-distro-import.png)

## Add WSL specific components like a default user

By default when using `--import`, you are always started as the root user. You can set up your own user account, but note that the set up process will vary slightly based on each different Linux distribution.

To set up user account with the CentOS distribution we just imported, first open PowerShell and boot into CentOS, using the command:

```PowerShell
wsl -d CentOS
```

Next, open your CentOS command line. Use this command to install sudo and password setting tools into CentOS, create a user account, and set it as the default user. In this example, the username will be 'caloewen'.

> [!NOTE]
> You will want to add the username to the sudoers file so that enables the user to use sudo. The command `adduser -G wheel $myUsername` adds the user `myUsername` to the wheel group. Users in the wheel group are automatically granted sudo privileges and can perform tasks requiring elevated permission.

```bash
yum update -y && yum install passwd sudo -y
myUsername=caloewen
adduser -G wheel $myUsername
echo -e "[user]\ndefault=$myUsername" >> /etc/wsl.conf
passwd $myUsername
```

You must now quit out of that instance and ensure that all WSL instances are terminated. Start your distribution again to see your new default user by running this command in PowerShell:

```PowerShell
wsl --terminate CentOS
wsl -d CentOS
```

You will now see `[caloewen@loewen-dev]$` as the output based on this example.

![Example of the code above running in WSL](./media/run-any-distro-customuser.png)

To learn more about configuring WSL settings, see [Configure settings with .wslconfig and wsl.conf](./wsl-config.md).

## Use a custom Linux distribution

You can create your own customized Linux distribution, packaged as a UWP app, that will behave exactly like the WSL distributions available in the Microsoft Store. To learn how, see [Creating a Custom Linux Distribution for WSL](./build-custom-distro.md).
