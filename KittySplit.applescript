-- KittySplit: Drag a folder to create a vertical split in Kitty
-- https://github.com/Cshiyuan/kitty-split-drop

on open theItems
    set kittenBin to "/Applications/kitty.app/Contents/MacOS/kitten"

    -- Find the kitty remote control socket
    set socketPath to do shell script "ls /tmp/kitty-socket-* 2>/dev/null | head -1"
    if socketPath is "" then
        display dialog "Cannot connect to Kitty." & return & return & "Make sure Kitty is running and kitty.conf contains:" & return & "  allow_remote_control yes" & return & "  listen_on unix:/tmp/kitty-socket" buttons {"OK"} default button "OK" with icon caution
        return
    end if
    set socketArg to "unix:" & socketPath

    repeat with anItem in theItems
        set itemPath to POSIX path of anItem

        -- Only handle directories
        try
            do shell script "test -d " & quoted form of itemPath
        on error
            return
        end try

        -- Switch to splits layout (vsplit only works with this layout)
        do shell script quoted form of kittenBin & " @ --to " & quoted form of socketArg & " goto-layout splits"

        -- Create a vertical split with the folder as working directory
        do shell script quoted form of kittenBin & " @ --to " & quoted form of socketArg & " launch --type=window --location=vsplit --cwd=" & quoted form of itemPath
    end repeat

    -- Bring Kitty to the foreground
    tell application "kitty" to activate
end open
