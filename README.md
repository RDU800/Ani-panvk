# Read this first

Every new build isn't a massive list of patches. Instade 1 or 2, maybe 3 patches and having 3 is rare. basically, I add something. either to fix something or add a new feture or improve something and if it works. it stays in and if it dosen't, I remove it. If it dosen't do anything. I move on to the next patch. So..... this is targetting bifrost v7. I have a redmi 14c. Which uses a g81 ultra. ut has a g52 mc2. So, all of these are tested g52 mc2 gpu and is working. I don't have any other device and if you've got a issue. Well, point it out and I will look into it. I can't guarantee a fix immediately. But, I will get to it.

# Winlator Mali Plus

Ok, 1st thing 1st. I used Dxvk 2.4.1 gplaysync and vkd3d 2.14.1 and d7vk 1.9
First thing you need to know here is, this will run most of the game you need. A x86 container will handel direct 8-12. No problem if the application is 64bit. 32bit applications crash on directX 10 and direct 7 doesn't work. A x86 container is recommended for directx 8 and 9 applications.
For arm64 containers Everything runs. From direct 7 to 12, vulkan and openGL, everything works. Now here comes the buuuuuuut,
arm64 container aren't recommended for directx 7,8 and 9 on compmpatabilty mode and the rest. performance mode handels it fine. These container give off the worse performce for these, so.... Stay away and use these container for direct 10 and futhur. Yes, for newer games too.
These should cover most of it. Now, There are some issues I need to iron out. But, I am working on it. There is a issue with 2d games. Yes, 2d games. Some games render on a black screen.

# Android ports

So, I've been mostly working on the driver for some ports. When I say ports, I mean a port. MGS revengece.
<img width="1640" height="720" alt="1000333912" src="https://github.com/user-attachments/assets/e02426df-e568-488f-ad5a-706cfc0ba092" />

I've been cracking down on issues for that game one by one and got it to run the game on 360p 17fps on the device I am testing on. Frame gen breaks the game. So don't use it, I am actually working on a patch for that curently. I haven't even forcused on PC side belive it or not. After dropping that patch, I'm going to forcus on PC games a little.
I've also got a issue saying that the cube is rendering on a black screen on a kirin 990. Without logs, what I can do mostly for that is examing soulexist's panvk and then apply the patches from his to this one. I am testing on a much weaker g81 ultra. I'm trying to push this futhur that what it could do.

# Other emulator.

So, there are a ton of emulators. Ps2, xbox. vita... etc etc. Yes, etc is an emulator. I was just joking don't look it up.
So, this driver forcuses more on, let's say heaver stuff. I think.
Ok, so there is my own driver called Ani-Driver, that is made for those stuff in mind.
It's a fork of malisx. Which is futhure in terms of updates.
So, what changes between malisx and my driver is......... well, malisx better at the cpu side while my driver is better at the gpu side.
It could be getting closer. I mean, I haven't even updated my driver for a while. But, if it gives you better performece. Use it.

# Something extra to know.

So...... non of the drivers I've tested so far for my device is faster than the system driver. Sure they provide better fps. But, there's a gap no driver came even close to match that speed. A 17ms diffrence and that was on malisx. The fastest one I found. Meaning these driver could be pushed even furthur. I'm not a expert on this subject. That is my take on it and AI needs a lot of data to write a patch. 
I recently noticed that driver development got slower. IDK why, but I will continue on. my goal is pushing this device as futhur as possible.

# Ani-driver-V7

A panvk driver for bifrost v7 architecture.
Ok, work started on this project first as a malisx fork. after seeing the celling of that driver, I decided to go for the mesa route.
This is loosly based on jim-vulkan's panvk. well, the base is his work and I added my own tweaks and small fixes targeted towards bifrost architecture.
This is also driven by AI. I understands a little avout reading these scripts and writing them. so most of the stuff inside is written by AI. Some small sections are written by, I mostly test the driver and give reports to the AI and based on that reports it asks me on what to impliment or fix and I choose which and we go through it. Fix errors along the way and sometimes see what other drivers did for that specific thing. It's fun and takes a lot of time. but either way, if this works on your device, atleast open a issue postand show a screenshot playing a game or two.
The biggest reason for this was that meme where, fine I'll fo it myself. If you belive that, sorry that was a lie. 
I actually started this, almost by accident. well, the malisx fork happened because I want to see how much futhur I can push it with AI. and here we are, with a panvk driver no less. 
