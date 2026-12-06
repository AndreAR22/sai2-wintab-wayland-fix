heya :D

for those running sai2 with raw wine in wayland
you might have issues with pressure

for what i understand, a wine update broke the WinTab thinggg on Xwayland, and someone (https://github.com/codicusmaximus/CrapStudioPaint) made an LD_PRELOAD shim (wintab-xi1-fix, originally for Clip Studio Paint) that works as a workaround

the shell executable **run.sh** just loads that shim and executes sai2.exe in the same directory (with your Wine prefix)

(opencode assisted btw)
