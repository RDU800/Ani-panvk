# Read this first. 

First downloading a new build.
Just download one build. When you see a new release for that day. or just download everything.
the reason is, I add something and then if I find something wrong with that something I added, I change it or remove it. basically, trying one thing at a time. keeps what works and removes what dosen't.

I don't have a pc and this whole thing is done on the exact device I'm testing this on. yes, Including building, testing this driver.

I've written the whole workflow file as in a way, that I could just add one patch at a time and it automatically buulds on the next build. The build is automated, the reason for there being so many releases.
I also remove builds that dosen't work and then, move the patch file to that "Failed patch" folder.

You can also add something on top, the best way to do that is fork it and write a .patch file to patches-jv folder. Yes, every patch I applied is in that exact folder.

So...This is tested on a g52 mc 2 and I've been mostly forcusing on a xbox 360 port these days. You can check the video here

https://youtu.be/HXd94LqDRdU?si=-q8nlLOLXeLkAT3z

This is running while the recording and a log is being ran on the background. So you know, what to expect. There are issues, I'm not going to lie

https://youtu.be/9n32xbW5w1o?si=ZRAPm68JCtYovIMZ

some enemies give off this, or even on some locations. I'm really trying to pinpoint this issue down. I can't still pinpoint the exact issue here. For good news, every AI, every test pointed at saying I couldn't get the game to run around those fps numbers on the g81 ultra chip. Well...
suprisingly, A g81 ultra is chip that could. punch way above their height. I noticed that when first malisx came on to the scene and gave me the inspiration to make a driver on my own. which is what Ani-driver is, it was a fork of malisx and is forcused on mali g52 improvemts. The next point cover about that driver. oh and this one is called ani-panvk.

# ps2, xbox and other emulators. 

So.... there is an another driver I made, that is like weeks old and outdated and still gives me the best fps on those emulators. 
Armsx2 and boxforever to be specific. 

https://github.com/RDU800/Ani-driver/releases/tag/ani-driver-build-8-run66. 

this driver is a fork of Malisx2 and  sometimes it performance better than malisx and some times it dosen't. The best example here is zone of enders the 2nd runner. 
both ran under 50fps. (you know PAL is the way to go for weak devices) but is running with better fps there. 

For boxforever(a fork of hakux, that's forcused on mali gpus) stabel 60fps on ninja gaiden black. Rarely dropping to 55-60.

# Pc emulation 

For pc, Honestly, This driver should be the driver for that exact thing and I haven't touch any pc games still yet. Basically, it will run. I tesed AIO tests. Everything ran. Don't expect great performance. I haven't touch many ports either. 

# My advice for customs driver. 

I think most users of weak phone know that keepig multiple drivers is the way to go. becuase some perform better on somethings better than others. 

For example, as I'm writing this, FirstoneRR's 4.0 dropped. which actually gave me the best PS vita uncharted performce. When there isn't much to render, the driver actually has better fps number than the system driver. The secound a loads get put on it, the fps drops to the same numbers as other drivers there. but, It was progress. Still the system driver is the best way to go for PS Vita. 

What I do is basically, look at other deivers and keeps what works on for my device. If I don't find a solution for something, I add tons of logs and then, try to figure out what is exactly going wrong and fix it. That habit is the reson why I got those fps numbers for MGS Revengece. I haven't tested any other port. There are a few I would like to forcus. I'm actually in the process of bringing my performance improvements from my other driver to this for xbox emulation. After that I might tackel something else. 
