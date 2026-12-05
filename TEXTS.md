# All game text

Every tutorial card, dialogue line and quest log line in the game, in story order (title screen and credits left out).
Generated from the source files; edit the files listed under each heading, not this list. 394 tutorial and dialogue lines.
Format: **Speaker** *(mood)*: text. No mood = the speaker's first portrait. ⚠ = something to look at.

⚠ Mayor Bouffant and Ondine have no portrait art in speakers.json yet, so all their lines show without a picture.

## 1. Tutorial cards

### Opening, after the first box pick-up (`levels/opening_director.gd`, INTRO_PAGES)

1. *[raise.png]* Right-click to raise the box. Now you're looking through its little hole.
2. *[photo.png]* Hold left-click to open its shutter and let go after a few seconds. Whatever stays put will be clear in the photo, and whatever moves becomes blurry.
3. *[peek.png]* Press E to peek at your photo. Take as many as you like: you keep the image after peeking, and taking another photo overwrites it.

### Opening, the exposure bar (`levels/opening_director.gd`, METER_TEXT)

1. *[no picture]* The bar you see under the finished portrait shows how good the exposure balance is. Too short means too dark, and too long means washed out.

### Double exposure, after Ondine's intro (`characters/ondine.gd`, TUTORIAL)

1. *[double_1.png]* Ondine wants to be in one picture twice. The box can do it: two moments on the same plate.
2. *[double_2.png]* Raise the box and hold left-click while she holds her first pose. Let go as soon as she starts to twirl.
3. *[double_3.png]* Once that's done, don't press E yet, and keep the box raised: lowering it develops the plate too.
4. *[double_4.png]* When she stops in her second pose, hold left-click again.
5. *[double_5.png]* When you're done, press E to develop and peek, and see the result.

## 2. Dialogue

Client keys: intro → hint → (given) → happy / unhappy_* / funny on hand-over → after.

## Opening — the cabin

### Opening (`data/dialogue/opening.json`)

#### `wake` — waking up in the cabin
- **Gaston** *(idle)*: Mmf. Morning already.
- **Gaston** *(thinking)*: My back hurts... maybe because I'm too old, wait, I am old...
- **Gaston** *(thinking)*: Alright, who cares, let's see what an old man like me should do this morning. Fix the chair? Feed the birds? Fix the chair and feed the birds, maybe?

#### `box_found` — finding the box
- **Gaston** *(hands_crossed)*: Huh... I don't remember building whatever this thing is on the bench...
- **Gaston** *(thinking)*: It's a box, pretty scrappy I'd say, and it has a somewhat odd hole in it.
- **Gaston** *(hands_crossed)*: Did I actually build this? I must have. It has my bad nails in it.

#### `plate_found` — finding the plates
- **Gaston** *(hands_out)*: There's a plate inside... hold on... is that a picture on it?!
- **Gaston** *(hands_out)*: No way! That's my fireplace! It literally drew an image of my fireplace by itself!
- **Gaston** *(hands_crossed)*: The hole seemed to be pointing at the fireplace.
- **Gaston** *(thinking)*: That means whatever that hole's facing, it will draw anything in front...
- **Gaston** *(hands_out)*: Well then, let's see what this weird scrappy box can do.

#### `first_photo` — after the first photo
- **Gaston** *(hands_out)*: It actually captured a cactus, that's cool!
- **Gaston** *(hands_crossed)*: But wait, the cat's gone, Biscuit is literally gone like a haze.
- **Gaston** *(hands_crossed)*: The cactus was standing still, while Biscuit wasn't...
- **Gaston** *(thinking)*: So anything still can be captured while leaving moving things as a smudge... Interesting.

#### `first_photo_miss` — first photo missed the cactus
- **Gaston** *(hands_crossed)*: Hmm. Not much of a cactus in that one.
- **Gaston** *(hands_out)*: Let's try again... maybe standing still would help, just like how it captured my fireplace.

#### `door_not_yet` — trying the door too early
- **Gaston** *(hands_crossed)*: Not really the time to head outside. I feel like I have something to do first...

#### `margot` — Margot at the door
- **Margot**: Hey Grandpa!
- **Gaston** *(hands_out)*: Margot! Where did you come from?
- **Margot**: The door is literally open, why shouldn't I come in? That's a weird habit of yours...
- **Margot**: Anyway, what were you doing with that box? You looked strange today.
- **Gaston** *(hands_out)*: It's just this... This box just drew a picture of a cactus on its own.
- **Gaston** *(hands_crossed)*: See that? The cactus is there, and Biscuit was actually there but the box didn't draw it.
- **Margot**: Wait, really? That's awesome! It's like... witchcraft or something.
- **Margot**: People need to know this, gramp gramp! You should definitely submit this for the exhibition, it's in three days!
- **Gaston** *(hands_out)*: An exhibition? Of what? I have one cactus, a smudgy cat that barely existed, and a picture of my fireplace.
- **Margot**: So take more!
- **Margot**: Why don't you go out to the town and draw more pictures with that box, maybe locals, animals, anything!
- **Gaston** *(hands_crossed)*: Three days?
- **Gaston** *(thinking)*: Hmmm...
- **Gaston** *(hands_crossed)*: Well, it wouldn't hurt to try... Thanks, kiddo.
- **Margot**: No problem, gramp! I'll let the whole town know you got something worth a house!

## Chapter 1 — the square

### Chapter 1 story (`data/dialogue/chapter1.json`)

#### `arrive` — arriving in the square
- **Gaston** *(idle)*: Well... it's been a while since I visited the town.
- **Gaston** *(thinking)*: Let's see... maybe it's been one week... two weeks? Yeah, don't care, I'm too old to remember.
- **Gaston** *(hands_crossed)*: Now, about that picture, let's see who we can deal with...

#### `vermillon` — Sir Vermillon scene
- **Sir Vermillon** *(palms_out)*: Well, well! Old Gaston, it's been a while, eh? You haven't come out of your small cabin in a while.
- **Gaston** *(hands_crossed)*: Vermillon...
- **Sir Vermillon** *(idle)*: Why the long face, hm? And what is that weird box you're carrying?
- **Gaston** *(hands_out)*: Uuh, this box can draw a picture on its own as long as I point its hole towards the object.
- **Sir Vermillon** *(grumpy)*: Draw a picture? On its own? Nonsense!
- **Gaston** *(hands_out)*: I mean, you can go ahead and take a look at these results...
- **Sir Vermillon** *(grumpy_eyes_open)*: ...
- **Sir Vermillon** *(idle)*: Seriously, that's your art? There're white smudges in the picture!
- **Gaston** *(hands_crossed)*: That's the crowd of people. Anything that moves gets hazy, it's pretty cool.
- **Sir Vermillon** *(idle)*: You think pictures taken by a machine are good enough?
- **Sir Vermillon** *(grumpy_eyes_open)*: A toy for fools! No machine will ever replace the artist's hand. Never. Ha. Ha ha.
- **Gaston** *(hands_crossed)*: ...
- **Gaston** *(thinking)*: I guess bro...
- **Sir Vermillon** *(grumpy)*: Get this, I will show my painting in the exhibition, and I know you will be stranded all alone.
- **Sir Vermillon** *(palms_out)*: Ta-ta, box man!

#### `end` — chapter end
- **Margot**: Yo gramp! Was that Sir Vermillon?
- **Gaston** *(hands_crossed)*: Yeah, kiddo, it was him...
- **Margot**: And? He seemed to be pointing at your box.
- **Gaston** *(hands_crossed)*: He doesn't seem to like the box, he thought I was rivaling him or something.
- **Margot**: Wait what, seriously?
- **Margot**: Grandpa, you actually have to try harder then! I saw you from the corner of the town, everyone seemed happy with your pictures!
- **Gaston** *(hands_crossed)*: ...
- **Gaston** *(hands_crossed)*: You've been spying on me?
- **Margot**: Just in case...
- **Gaston** *(thinking)*: But the picture already satisfied some people, this is huge...
- **Gaston** *(idle)*: Thanks for the motivation, kiddo. I'll keep exploring then.
- **Margot**: Ta-ta, gramps!
- **Gaston** *(hands_crossed)*: Seriously?

### Bernard the Bronze (`data/dialogue/bernard.json`)

#### `intro` — first talk, starts the job
- **Bernard the Bronze**: ...
- **Gaston** *(idle)*: ...
- **Bernard the Bronze**: ...
- **Gaston** *(idle)*: The statue seemed odd... am I too old for this?
- **Bernard the Bronze**: Excuse me?
- **Gaston** *(hands_out)*: Gah!
- **Gaston** *(hands_out)*: Sorry, thought you were... you know? not alive...
- **Bernard the Bronze**: Alive? I. Am. ART. Being a statue man is full dedication.
- **Bernard the Bronze**: I haven't moved since yesterday.
- **Gaston** *(hands_crossed)*: I don't think I need to know that...
- **Bernard the Bronze**: At last, why are you carrying that scrappy box? You're not the type of person who goes out so often.
- **Gaston** *(hands_out)*: Ah, it's a box that can draw anything I point it at.
- **Bernard the Bronze**: Draw, eh? Then capture my art! Draw me with that box!
- **Bernard the Bronze**: If it's possible, only me in the frame!
- **Gaston** *(hands_out)*: Alright, we can try that, just hold still then.

#### `hint` — talking again before the photo is right
- **Gaston** *(hands_crossed)*: Bernard stays put while everyone else is moving by, I can use that cat and cactus trick from before, it should work.
- **Gaston** *(hands_crossed)*: But I can't open it for too long or too short... it's gonna ruin the way it looks.

#### `happy` — hand-over: good photo
- **Bernard the Bronze**: Magnificent. It looks... realistic!
- **Bernard the Bronze**: You are the true definition of an artist.

#### `after` — talking again after the good photo
- **Bernard the Bronze**: ...
- **Bernard the Bronze**: I'm grateful for your effort to draw a picture of me.
- **Bernard the Bronze**: But I am still a bronze statue. Bernard the Bronze.

#### `unhappy` — hand-over: bad photo (generic)
- **Bernard the Bronze**: No, no, no. This is not art. Try again, box man.

#### `unhappy_too_dark` — hand-over: photo too dark
- **Bernard the Bronze**: Eh, why is it so dark? I don't think it's nighttime already.
- **Gaston** *(hands_crossed)*: Too quick. The box needs more time.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Bernard the Bronze**: Did you spill milk on it?
- **Gaston** *(thinking)*: Too long. The light flooded the plate.

#### `unhappy_passersby_visible` — hand-over: passersby left in the photo
- **Bernard the Bronze**: Who is THAT? Some fool is standing in my masterpiece!
- **Gaston** *(hands_crossed)*: Someone held still too. I need people moving, or maybe I can change the angle.

#### `unhappy_bernard_missing` — hand-over: bernard not in the photo
- **Bernard the Bronze**: Ah yeah, I don't remember asking you to take a picture of everything but me.

#### `funny` — hand-over: subject came out see-through
- **Bernard the Bronze**: Why am I see-through?! I am BRONZE, not glass!
- **Gaston** *(hands_out)*: Did you... scratch your nose?
- **Bernard the Bronze**: ...It was itchy, but SILENCE, do your work, box man.

#### `retry` — ⚠ UNUSED (old plate limit, removed in T-317)
- **Gaston** *(hands_out)*: Out of plates. Back to the cabin for fresh ones...
- **Bernard the Bronze**: I will wait. Waiting is my art.

### Babette (`data/dialogue/babette.json`)

#### `intro` — first talk, starts the job
- **Babette** *(waving)*: Oh! Monsieur Gaston! It's been a while, good to see you!
- **Gaston** *(hands_crossed)*: Babette, it's nice to see you.
- **Babette**: What are you carrying, there? Is that a box?
- **Gaston** *(hands_out)*: It's a box that can draw a picture of anything I point it at.
- **Gaston** *(hands_crossed)*: It works pretty quickly too.
- **Babette** *(waving)*: Really? That's wonderful!
- **Babette**: Could you maybe draw a picture of my shop? Make sure the sign fits.
- **Babette**: I was also wondering if it's possible without any people in the frame.
- **Gaston** *(hands_out)*: Just like Bernard's, huh? Well, that's possible, your customers never stop coming anyway.
- **Babette** *(waving)*: I know! Isn't it terrible? Oh, a customer! Excuse me!

#### `hint` — talking again before the photo is right
- **Gaston** *(hands_crossed)*: They pop in and out like cuckoo birds. Hold the box open long enough and they'll smear away...
- **Gaston** *(hands_crossed)*: ...but this sign is pale paint. Too long and it melts into milk. Quicker than with Bernard.

#### `happy` — hand-over: good photo
- **Babette**: Look at it! It looks wonderful!
- **Babette** *(giving_croissant)*: Take a croissant. Or maybe two!
- **Babette**: Don't tell anyone you got it for free~

#### `after` — talking again after the good photo
- **Babette** *(waving)*: Monsieur Gaston! Thank you for the picture earlier.
- **Babette**: I haven't seen my store in such detail in ages.

#### `unhappy` — hand-over: bad photo (generic)
- **Babette**: Hmm. Not quite. Try again, dear?

#### `unhappy_too_dark` — hand-over: photo too dark
- **Babette**: Is my bakery closed in this one? It looks closed.
- **Gaston** *(hands_crossed)*: Too quick. The box needs a little longer.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Babette**: It's all flour! My sign is just... flour!
- **Gaston** *(hands_crossed)*: Too long. Need to hold it quicker.

#### `unhappy_customers_visible` — hand-over: customers left in the photo
- **Babette**: I don't want to be that person, but there seemed to be someone in the frame. Would you care to try again, dear?
- **Gaston** *(hands_crossed)*: Someone stood still. I need them moving, or maybe change the angle.

#### `unhappy_shop_sign_missing` — hand-over: shop_sign not in the photo
- **Babette**: Ah, what a lovely sky! I hope you didn't forget my task.

#### `retry` — ⚠ UNUSED (old plate limit, removed in T-317)
- **Gaston** *(hands_out)*: Out of plates again. Back for fresh ones.
- **Babette** *(giving_croissant)*: Take a pastry for the road!

### Jules and Amélie (`data/dialogue/newlyweds.json`)

#### `intro` — first talk, starts the job
- **Jules** *(hand_out)*: Amélie, you okay? You're not upset, right?
- **Amélie**: What? No! I'm very happy, it's just, I'm just too happy that I can't stop thinking about our future, hehe...
- **Jules**: Ah, hello, sir. Sorry, we were just enjoying the time together, were we bothering you?
- **Gaston** *(idle)*: Totally not, I was just wondering why she is shaking...
- **Amélie**: We were married this morning, y-you know? A little time spent together isn't going to hurt, right?
- **Jules**: Say, what is that thing you're carrying? It looks like you could put on a special show.
- **Gaston** *(hands_out)*: It's a box that draws anything in seconds, by itself.
- **Jules**: Huh, impressive... Never heard of such a thing before.
- **Jules** *(hand_out)*: Do you mind using that box on us? I would like a picture of both of us together.
- **Gaston** *(hands_crossed)*: Of course not, just be still, you two, this thing smudges anything that is moving.
- **Jules** *(hand_out)*: Amélie, darling... I think you have to stand still for it.
- **Amélie**: I AM standing still! I'm just... very happy! Oh, look, a pigeon!
- **Gaston** *(hands_crossed)*: These two really are polar opposites, maybe there's a way to calm her down first?

#### `hint` — talking again before the photo is right
- **Gaston** *(hands_crossed)*: She keeps looking around the garden. Maybe there's something here that would make her stop and smile...
- **Jules** *(hand_out)*: She, um... she does love flowers. I saw one growing by the fence, maybe you can pluck one out.
- **Amélie**: Blue flower, especially... They are... They are beautiful.

#### `given` — after you give them the item
- **Amélie** *(holding_flower)*: For me? Oh... it's beautiful.
- **Jules** *(smiling)*: Well? This is your chance, sir.
- **Gaston** *(hands_out)*: Right, just hold that pose!

#### `happy` — hand-over: good photo
- **Amélie** *(holding_flower)*: I-it's actually us, it's beautiful. Jules, this is beautiful.
- **Jules** *(smiling)*: I can see that, Amélie.
- **Jules** *(smiling)*: Thank you for your time, sir, we definitely loved it.

#### `after` — talking again after the good photo
- **Amélie** *(holding_flower)*: Monsieur! We keep looking at it. Jules has looked at it nine times.
- **Jules** *(smiling)*: Make it ten, I'm just focused on how calm we are here... We've never looked calm in our lives.
- **Amélie** *(holding_flower)*: When we're old and wrinkly, we'll still have this morning. Thank you.

#### `unhappy` — hand-over: bad photo (generic)
- **Jules**: It's... almost us. S-sorry, could we try again?

#### `unhappy_amelie_missing` — hand-over: amelie not in the photo
- **Amélie**: Where am I?! I'm just a smudge next to Jules!
- **Jules** *(smiling)*: A very happy smudge, darling.
- **Gaston** *(hands_crossed)*: She has to stop wiggling first. Something to hold her attention, maybe...

#### `unhappy_jules_missing` — hand-over: jules not in the photo
- **Amélie**: I have a bad feeling if my husband's not in the frame with me...

#### `unhappy_too_dark` — hand-over: photo too dark
- **Jules**: Is it night in the picture? We were married in the morning.
- **Gaston** *(hands_crossed)*: Too quick. A little longer.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Amélie**: We look like two ghosts in the snow!
- **Gaston** *(hands_crossed)*: Too long. The light flooded in.

#### `funny` — hand-over: subject came out see-through
- **Amélie**: Why am I see-through?! Am I a ghost bride?!
- **Jules** *(smiling)*: A beautiful ghost bride.
- **Gaston** *(hands_crossed)*: Half wiggle, half still. Almost there.

#### `retry` — ⚠ UNUSED (old plate limit, removed in T-317)
- **Gaston** *(hands_out)*: Out of plates. I'll fetch more.
- **Amélie**: We'll wait! We have the rest of our lives!

## Chapter 2 — the market

### Chapter 2 story (`data/dialogue/chapter2.json`)

#### `arrive` — arriving at the market
- **Gaston** *(idle)*: Alright, I can't believe another day has passed.
- **Gaston** *(hands_crossed)*: Let's see, Margot left me a note right under my bed. Good thing he didn't just barge in.
- **Gaston** *(thinking)*: "I'm so glad you tried experimenting with the box, gramp! I already told the whole town about it!"
- **Gaston** *(hands_out)*: This kid's always baffling, but I'm glad he's very eager about it.
- **Gaston** *(idle)*: Oh well, let's see who we can draw a picture of.

#### `sabotage` — Vermillon's gate sabotage
- **Sir Vermillon** *(palms_out)*: Well, well. Monsieur Gaston, bribing a poor penned goat with carrots, for the sake of your toy box?
- **Sir Vermillon** *(idle)*: A true artist lets his subject roam free. Allow me.
- **Gaston** *(hands_out)*: Wait, Vermillon, no, don't open th-

#### `shut_out` — walking into the shut gate
- **Gaston** *(hands_crossed)*: This is bad... Duchess is still out in the yard, and I've shut her out.
- **Gaston** *(thinking)*: I'll open the gate and let her back in. Once she's inside, I can close it.

#### `sabotage_after` — after the sabotage
- **Gaston** *(hands_crossed)*: Aw come on! She's out in the field now.
- **Gaston** *(thinking)*: Well, I still have the carrot. If I lay it just inside the fence, she'll come back in for it.
- **Gaston** *(thinking)*: Then I shut the gate behind her. Quickly, this time.

#### `end` — chapter end
- **Margot**: Grandpa! GRANDPA! Everyone at the market is talking about you!
- **Margot**: From Auntie Minou, then to that farmer! You are getting more popular!
- **Gaston** *(hands_out)*: That's nice, kiddo.
- **Margot**: What about Sir Vermillon? He should be impressed by it.
- **Gaston** *(hands_crossed)*: He... sabotaged me. I don't think he's the good kind, kiddo.
- **Margot**: Wait really? That is bad!
- **Margot**: Don't worry, grandpa, I'm sure that your box can be more popular than his painting.
- **Gaston** *(hands_crossed)*: Yeah, that's really kind of you.
- **Margot**: Then we should wait til the exhibition! The mayor literally wants you to draw him a picture with that box!
- **Gaston** *(hands_crossed)*: Wait, the mayor?
- **Margot**: Yuh uh!
- **Gaston** *(thinking)*: ...
- **Gaston** *(idle)*: That's pretty unbelievable, but I will come for the exhibition, kiddo, thanks for the heads up.
- **Margot**: Alrighty!

### Auntie Minou (`data/dialogue/minou.json`)

#### `intro` — first talk, starts the job
- **Auntie Minou**: Gaston! Gaston, darling! Is that really you? You haven't come down to the market in ages!
- **Gaston** *(hands_out)*: Minou. Good to see you're still as loud as ever.
- **Auntie Minou** *(head_scratch)*: Loud? I'm cheerful, darling. There's a difference.
- **Auntie Minou**: Now, Margot told the whole market about your box. He says it draws pictures all by itself!
- **Gaston** *(hands_crossed)*: That kid really did tell everyone...
- **Gaston** *(hands_out)*: Well, it's true. It draws anything I point it at.
- **Auntie Minou**: Then point it at my Biscuit! I want a picture of her, nice and clear.
- **Auntie Minou**: Just her, mind you. None of these market people walking about, they'd only spoil it.
- **Gaston** *(hands_crossed)*: Biscuit, huh?
- **Gaston** *(thinking)*: Last time she came out as a little haze on my windowsill. That cat never sits still for anyone.

#### `hint` — talking again before the photo is right
- **Gaston** *(thinking)*: Biscuit only stops for one thing: food. I saw a fish on a crate at the fish stall.
- **Gaston** *(thinking)*: If I put it down on the street near Minou, she should sit and eat. Then I keep the box open long enough for the crowd to turn into haze.

#### `happy` — hand-over: good photo
- **Auntie Minou**: Oh! OH! Gaston, look at her whiskers! I can count every single one!
- **Auntie Minou**: Biscuit, darling, you're going to be in an exhibition!
- **Gaston** *(hands_out)*: She's quite the model when there's fish involved.

#### `after` — talking again after the good photo
- **Auntie Minou**: Gaston, darling! I've already shown Biscuit's picture to half the market.
- **Auntie Minou** *(head_scratch)*: She pretends she doesn't care, but she keeps sitting right next to it. Thank you, really.

#### `unhappy` — hand-over: bad photo (generic)
- **Auntie Minou** *(head_scratch)*: Hmm... that isn't Biscuit's best side. Could you try again, darling?

#### `unhappy_too_dark` — hand-over: photo too dark
- **Auntie Minou** *(head_scratch)*: Why is it so dark? Did you draw her at night?
- **Gaston** *(hands_crossed)*: Too quick. The box needs more time.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Auntie Minou**: She's all white! Biscuit isn't a cloud, Gaston, she's a cat!
- **Gaston** *(thinking)*: Too long. I need to let go quicker.

#### `unhappy_market_crowd_visible` — hand-over: market crowd left in the photo
- **Auntie Minou** *(head_scratch)*: Who's that standing next to Biscuit? I didn't ask for strangers in my picture.
- **Gaston** *(hands_crossed)*: Someone stood still in the crowd. I need to hold it longer, or maybe change the angle.

#### `unhappy_biscuit_missing` — hand-over: biscuit not in the photo
- **Auntie Minou**: Lovely street, darling. But where's my cat?
- **Gaston** *(thinking)*: Biscuit wandered off. She needs a reason to stay put.

#### `funny` — hand-over: subject came out see-through
- **Auntie Minou**: Biscuit's see-through! Gaston, what did you do to my baby?!
- **Gaston** *(hands_crossed)*: She kept moving, just like the first time... Something to eat might keep her still.

### Farmer Bastien (`data/dialogue/bastien.json`)

#### `intro` — first talk, starts the job
- **Farmer Bastien**: ...
- **Gaston** *(idle)*: Morning, Bastien.
- **Farmer Bastien**: Hm. Gaston. Didn't think you'd walk all the way up here.
- **Farmer Bastien**: What's that under your arm? A box?
- **Gaston** *(hands_out)*: It draws a picture of anything I point it at. All by itself.
- **Farmer Bastien**: Pah. Margot's been shouting about it all morning. Thought he made it up.
- **Farmer Bastien**: ...Fine. If it really draws, draw Duchess. Best goat in the valley. The fair wants a picture of her.
- **Gaston** *(hands_crossed)*: She does seem... busy.
- **Farmer Bastien**: She's a goat. Goats don't stand still for anybody.

#### `hint` — talking again before the photo is right
- **Gaston** *(thinking)*: Good thing she's shut in the pen, but she won't stop pacing around.
- **Gaston** *(thinking)*: Something to keep her busy... There's a vegetable field past the pen. A carrot by the gate should do it.

#### `happy` — hand-over: good photo
- **Farmer Bastien**: ...Hm.
- **Farmer Bastien**: That's her. Every hair. Even the beard.
- **Farmer Bastien**: Don't tell Margot I said so, but... that's a good box.

#### `after` — talking again after the good photo
- **Farmer Bastien**: Still here?
- **Farmer Bastien**: ...Duchess sniffed the picture this morning, then tried to eat it. Means she likes it.
- **Farmer Bastien**: Thank you. There, I said it. Don't make me say it again.

#### `unhappy` — hand-over: bad photo (generic)
- **Farmer Bastien**: That's no prize picture. Again.

#### `unhappy_too_dark` — hand-over: photo too dark
- **Farmer Bastien**: Is that a goat or a sack of coal?
- **Gaston** *(hands_crossed)*: Too quick. The box needs more time.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Farmer Bastien**: She looks like a sheep. A pale, sad sheep.
- **Gaston** *(thinking)*: Too long. I need to let go quicker.

#### `unhappy_duchess_missing` — hand-over: duchess not in the photo
- **Farmer Bastien**: Nice fence. Where's my goat?
- **Gaston** *(thinking)*: She wandered out of the frame. I need her shut in, and something to keep her there.

#### `funny` — hand-over: subject came out see-through
- **Farmer Bastien**: She's see-through! You turned my goat into a ghost!
- **Farmer Bastien**: ...Pah. Boxes.
- **Gaston** *(hands_crossed)*: She kept moving. Something to eat would keep her still.

### Mimi and Momo (`data/dialogue/twins.json`)

#### `intro` — first talk, starts the job
- **Mimi**: Momo! Momo, look! It's the box man!
- **Momo**: The one Margot talked about? The box that draws by itself?
- **Gaston** *(hands_crossed)*: Box man... I guess that's me now.
- **Mimi**: Can you draw us? Please please please!
- **Momo**: A family one! Maman wants one for the mantelpiece!
- **Gaston** *(hands_out)*: Sure, but you two have to stand still for a few seconds, alright?
- **Momo**: We can do that! Watch!
- **Gaston** *(hands_crossed)*: ...
- **Gaston** *(thinking)*: They're already gone.

#### `hint` — talking again before the photo is right
- **Gaston** *(thinking)*: Nothing stops these two... except maybe something sweet.
- **Gaston** *(thinking)*: The pastry stall at the top of the market had cupcakes. Kids sit down to eat cake. Mostly.

#### `given` — after you give them the item
- **Mimi** *(looking_at_cupcake)*: CUPCAKE!
- **Momo** *(holding_cupcake)*: Sit, sit, sit! We have to sit for cake!
- **Gaston** *(hands_out)*: Now's my chance, while they're eating.

#### `happy` — hand-over: good photo
- **Mimi**: That's US! Momo, that's us!
- **Momo**: I look like a grown-up! A small grown-up!
- **Mimi**: Maman is gonna cry. She cries at everything. Thank you, Monsieur Gaston!

#### `after` — talking again after the good photo
- **Mimi**: Monsieur Gaston! Maman cried, just like we said!
- **Momo**: Then she laughed, then she cried again, then she told us not to touch it.
- **Mimi**: We touched it a little.

#### `unhappy` — hand-over: bad photo (generic)
- **Momo**: Where are we? Is that us? I can't tell!

#### `unhappy_too_dark` — hand-over: photo too dark
- **Mimi**: It's all dark! Did you draw us at night?
- **Gaston** *(hands_crossed)*: Too quick. The box needs more time.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Momo**: We're all white! Like flour! Like CAKE!
- **Gaston** *(thinking)*: Too long. I need to let go quicker.

#### `unhappy_mimi_missing` — hand-over: mimi not in the photo
- **Mimi**: Where's ME? I want to be in it too!
- **Gaston** *(thinking)*: Both of them have to sit still at the same time. Something sweet might do it.

#### `unhappy_momo_missing` — hand-over: momo not in the photo
- **Momo**: Where's ME? Mimi is hogging the picture!
- **Gaston** *(thinking)*: Both of them have to sit still at the same time. Something sweet might do it.

#### `funny` — hand-over: subject came out see-through
- **Mimi**: We're GHOSTS! Momo, we're ghosts!
- **Momo**: Wooooo! Do another one! Do another one!
- **Gaston** *(hands_crossed)*: They need to sit still... Something sweet, maybe.

## Chapter 3 — the festival

### Chapter 3 story (`data/dialogue/chapter3.json`)

#### `arrive` — arriving at the festival
- **Gaston** *(idle)*: Day three already... my legs were not built for this much walking.
- **Gaston** *(thinking)*: The festival is tonight, and the exhibition is tomorrow. The mayor wanted his picture drawn, right?
- **Gaston** *(hands_crossed)*: Let's go find him before he finds me first.

#### `gather` — everyone gathers for the group photo
- **Mayor Bouffant**: Citizens! Friends! Voters! Everyone, to the stage!
- **Mayor Bouffant**: Monsieur Gaston will now draw one picture of our whole town. Tonight. All at once!
- **Gaston** *(thinking)*: ...Will I? Everyone I've drawn so far, all in one picture?

#### `vermillon` — Sir Vermillon scene
- **Sir Vermillon** *(palms_out)*: The whole town in one picture? With that scrappy box? Oh, this I have to see.
- **Sir Vermillon** *(idle)*: Look at them, Gaston. Fidgeting, chatting, chasing cats. Not one of them can hold still.
- **Gaston** *(hands_crossed)*: They held still for me before. Each of them had their own reason to.
- **Sir Vermillon** *(grumpy_eyes_open)*: Then go ahead. In front of everyone. And when it comes out as one big smudge...
- **Sir Vermillon** *(grumpy)*: ...tomorrow the whole town will be looking at my paintings instead. Ta-ta, box man.
- **Gaston** *(hands_crossed)*: ...
- **Gaston** *(thinking)*: Alright then. Let's prove him wrong.

#### `after_photo` — after the group photo
- **Margot**: Gramps! You did it! The whole town, and nobody's a smudge!
- **Gaston** *(hands_out)*: Kiddo? You were here the whole time?
- **Margot**: Obviously! I wasn't gonna miss this.
- **Margot**: This one's going right in the middle of the exhibition tomorrow. Let's see Sir Vermillon top THAT.
- **Gaston** *(hands_out)*: Hm. Not bad for a scrappy box with a hole in it.

### Mayor Bouffant (`data/dialogue/mayor.json`)

#### `intro` — first talk, starts the job
- **Mayor Bouffant**: Ahem. AHEM. Citizens! Friends! Voters!
- **Gaston** *(idle)*: Mayor Bouffant? Margot told me you wanted a picture.
- **Mayor Bouffant**: Ah, you must be the box man! Yes, yes! The whole town has been talking about you.
- **Mayor Bouffant**: I want a picture of me at the height of my speech, with the festival glowing behind me.
- **Mayor Bouffant**: Only me, mind you. Nobody in front. Not one head, not one hat. I will not be upstaged by a hat.
- **Gaston** *(hands_crossed)*: A hat?
- **Mayor Bouffant**: A HAT.
- **Mayor Bouffant**: Don't worry about me, I shall hold my speech pose. I've practised it for years.
- **Gaston** *(thinking)*: He'll stay still up there, but the crowd won't... and it's getting dark too.

#### `hint` — talking again before the photo is right
- **Gaston** *(hands_crossed)*: People keep walking between me and the stage. If they keep moving, holding the box open longer should turn them into haze.
- **Gaston** *(thinking)*: It's getting dark too. The box will need more time than it did in daylight.

#### `happy` — hand-over: good photo
- **Mayor Bouffant**: Splendid! Me, the stage, the lights, and not a single hat!
- **Mayor Bouffant**: This is going straight into the town hall. Bigger than the bronze fellow's, of course.

#### `after` — talking again after the good photo
- **Mayor Bouffant**: Ah, the box man! The finest artist in town, after me, of course!
- **Mayor Bouffant**: I've shown the picture to the whole council. Twice. Thank you, Monsieur Gaston, truly.

#### `unhappy` — hand-over: bad photo (generic)
- **Mayor Bouffant**: No, no, this won't do. A mayor deserves better. Again!

#### `unhappy_too_dark` — hand-over: photo too dark
- **Mayor Bouffant**: Is that me, or a chimney at midnight?
- **Gaston** *(hands_crossed)*: Too quick for this light. The evening needs more time.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Mayor Bouffant**: I'm all white! Do I look ill to you?
- **Gaston** *(thinking)*: Too long. Even at night, the box can take in too much.

#### `unhappy_festival_crowd_visible` — hand-over: festival crowd left in the photo
- **Mayor Bouffant**: Who is THAT standing in front of me? Upstaged! At my own speech!
- **Gaston** *(hands_crossed)*: Someone stopped right in the frame. They need to keep walking, or maybe I can change the angle.

#### `unhappy_mayor_missing` — hand-over: mayor not in the photo
- **Mayor Bouffant**: A fine stage. A fine crowd. And where, exactly, is the Mayor?

#### `funny` — hand-over: subject came out see-through
- **Mayor Bouffant**: Why am I see-through?! People will say I have no substance!
- **Gaston** *(hands_out)*: Did you wave at someone in the middle of your speech?
- **Mayor Bouffant**: ...A voter. One must always wave at voters.

### Ondine (`data/dialogue/ondine.json`)

#### `intro` — first talk, starts the job
- **Ondine**: La la la... oh! Hello there! Are you here for the dancing?
- **Gaston** *(idle)*: Not really, I'm here to draw pictures with this box.
- **Ondine**: A box that draws pictures? Oh, how lovely! Then draw me!
- **Ondine**: No, wait... draw me TWICE! In one picture!
- **Gaston** *(hands_crossed)*: Twice?
- **Ondine**: My first pose here, my second pose over there. And all the twirling in between... nobody needs to see that part.
- **Gaston** *(thinking)*: She holds still in each pose, then spins across... Maybe the box can wait for both of them.

#### `hint` — talking again before the photo is right
- **Gaston** *(thinking)*: Catch her first pose, let go while she twirls, then hold again for the second one. All on the same plate.
- **Gaston** *(hands_crossed)*: If I keep it open through the twirl, it's all gonna turn into a smudge.

#### `happy` — hand-over: good photo
- **Ondine**: Two of me! Look at us, we're a duet!
- **Ondine**: I'll dance at your exhibition tomorrow. Both of me will!

#### `after` — talking again after the good photo
- **Ondine**: La la la... oh, it's the box man!
- **Ondine**: I keep looking at the picture, and I still can't believe there are two of me in it. Thank you, really!

#### `unhappy` — hand-over: bad photo (generic)
- **Ondine**: Hmm, no. That's not the dance I danced. Again!

#### `unhappy_too_dark` — hand-over: photo too dark
- **Ondine**: Am I dancing in a cupboard? It's so dark!
- **Gaston** *(hands_crossed)*: Too quick. Both poses together need more time.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Ondine**: Everything's white! Did I dance into a cloud?
- **Gaston** *(thinking)*: Too long. I should only open the box while she holds a pose.

#### `unhappy_ondine_pose1_missing` — hand-over: ondine_pose1 not in the photo
- **Ondine**: Only once? Where's my first pose? The pretty one, at the start!

#### `unhappy_ondine_pose2_missing` — hand-over: ondine_pose2 not in the photo
- **Ondine**: Only once? I said TWICE! Where's my second pose?
- **Gaston** *(hands_out)*: Right. Let go while she twirls, then hold again when she stops.

#### `funny` — hand-over: subject came out see-through
- **Ondine**: Why am I see-through?! I'm a ghost! A dancing ghost!
- **Ondine**: ...Actually, that's kind of lovely. But no. Again!
- **Gaston** *(hands_crossed)*: The twirl got into the picture. Only the poses, not the spinning.

### Finale guests (`data/dialogue/finale.json`)

Per guest: `<name>` while fidgeting, `<name>_calm` the moment they calm down, `<name>_still` talking again once calm.

#### `all_calm` — everyone is calm
- **Gaston** *(hands_out)*: That's everyone. Alright then... HOLD STILL A MINUTE!

#### `bernard` — fidgeting
- **Bernard the Bronze**: A crowd! A real crowd! I can't decide which way to face!

#### `bernard_calm` — just calmed
- **Gaston** *(hands_out)*: Bernard, your statue pose.
- **Bernard the Bronze**: ...Bronze. Unmoving. Magnificent.

#### `bernard_still` — talking again once calm
- **Bernard the Bronze**: Shh. Statues don't talk.

#### `babette` — fidgeting
- **Babette**: Oh dear, my hands won't stay still without something in them! Where's a croissant when you need one?

#### `babette_calm` — just calmed
- **Babette** *(giving_croissant)*: Ah, a croissant. Much better.

#### `babette_still` — talking again once calm
- **Babette**: Don't make me laugh, dear, I'll drop it.

#### `jules` — fidgeting
- **Jules**: Amélie can't stand still in a crowd like this... Do you maybe have a flower? Like last time?

#### `jules_still` — talking again once calm
- **Jules** *(smiling)*: She's smiling. I'm not moving an inch.

#### `amelie` — fidgeting
- **Amélie**: S-so many people! Where do I even put my hands?

#### `amelie_calm` — just calmed
- **Amélie** *(holding_flower)*: A flower... Oh, Jules. Alright, I can hold still now.

#### `amelie_still` — talking again once calm
- **Amélie** *(holding_flower)*: Still as a picture, hehe...

#### `minou` — fidgeting
- **Auntie Minou** *(head_scratch)*: Biscuit won't sit for anyone tonight! A fish, Gaston. She'd sit for a fish.

#### `minou_calm` — just calmed
- **Auntie Minou**: There, my darling, on my lap. Now we're both perfect.

#### `minou_still` — talking again once calm
- **Auntie Minou**: Biscuit says hurry up, darling.

#### `biscuit` — fidgeting
- **Gaston** *(thinking)*: Biscuit won't settle down. Minou knows what she likes.

#### `biscuit_still` — talking again once calm
- **Gaston** *(idle)*: Curled up on Minou's lap. Good cat.

#### `bastien` — fidgeting
- **Farmer Bastien**: Duchess is too excited. Pin her prize ribbon on and she'll stand proud. Here, take it.

#### `bastien_busy` — busy
- **Farmer Bastien**: Hands full, box man? Come back for the ribbon when they're empty.

#### `bastien_still` — talking again once calm
- **Farmer Bastien**: Look at her. A prize goat. Don't tell her I said that.

#### `duchess` — fidgeting
- **Gaston** *(thinking)*: Duchess won't stand still. Bastien has something for her.

#### `duchess_calm` — just calmed
- **Gaston** *(hands_out)*: There we go. A prize goat, standing proud.

#### `duchess_still` — talking again once calm
- **Gaston** *(idle)*: She hasn't moved since the ribbon went on.

#### `mimi` — fidgeting
- **Mimi**: We can't sit! We're too EXCITED!

#### `mimi_calm` — just calmed
- **Mimi** *(looking_at_cupcake)*: CUPCAKE! Sitting!

#### `mimi_still` — talking again once calm
- **Mimi** *(looking_at_cupcake)*: Mmmf.

#### `momo` — fidgeting
- **Momo**: No cupcake, no sitting! Those are the rules!

#### `momo_calm` — just calmed
- **Momo** *(holding_cupcake)*: Sit, sit, sit.

#### `momo_still` — talking again once calm
- **Momo** *(holding_cupcake)*: I'm sitting! Look!

#### `mayor` — fidgeting
- **Mayor Bouffant**: The whole town, in one picture! I should say a few words...

#### `mayor_calm` — just calmed
- **Gaston** *(hands_out)*: Your speech pose, Mayor. Just like before.
- **Mayor Bouffant**: Citizens! Friends! Hold... still...

#### `mayor_still` — talking again once calm
- **Mayor Bouffant**: Frozen mid-word. Like a true leader.

#### `ondine` — fidgeting
- **Ondine**: Music, lights, a crowd... I can't stop twirling!

#### `ondine_calm` — just calmed
- **Gaston** *(hands_out)*: Your second pose, Ondine. Hold it for me?
- **Ondine**: For you, monsieur? Just this once.

#### `ondine_still` — talking again once calm
- **Ondine**: Holding... beautifully.

## 3. Quest log

The card in the corner: a goal (title) and its lines, ticked when done.

### Opening (`levels/opening_director.gd`)

- **Goal: Find out what the box does**
  - Look around, there's something on the workbench (WASD to walk, Shift to hurry, F to look)
  - Raise the box (right-click)
  - Point the box at the cactus and hold left-click for a few seconds
  - Peek at the picture (E)
  - Try again: keep the cactus in view and hold left-click for a few seconds
- **Goal: Head to town**
  - Go out the front door and follow the forest path

### Chapter goals (`chapter_director.gd` exports in the level scenes)

The goal shows with a counter, e.g. "… (1/3)"; the done title replaces it when the chapter is complete.

- Goal: Find three locals who want their picture drawn *(bernard_square.tscn)*
- Goal: Find the last three pictures at the festival *(bernard_square.tscn)*
- Done: Day One done! The exhibition is in two days. *(bernard_square.tscn)*
- Hidden line (shows "???" until the other clients are done): The whole town: one picture of everyone in the festival square *(bernard_square.tscn)*
- Goal: Find three more locals to draw for the exhibition *(market.tscn)*
- Done: Day Two done! The exhibition is tomorrow. *(market.tscn)*
- Line (finale, once every guest is calm): Everyone's holding still: hold the shutter on them for a few seconds *(levels/finale.gd)*

### Client lines (`jobs/<client>.tres`)

Shown as "display_name: quest_text" once you've met the client. request_text is only shown if quest_text is empty, so today it is never shown.

- **Bernard the Bronze**: a picture of him with nobody else in the frame
  - *(request_text, not shown: Capture my art! Only me in the frame!)*
- **Babette**: a picture of her shop and its sign, with no customers in it
  - *(request_text, not shown: My shop and its sign, without any people in the frame.)*
- **Jules & Amélie**: a picture of both of them together, nice and clear
  - *(request_text, not shown: A picture of both of us together.)*
- **Auntie Minou**: a picture of Biscuit, nice and clear, with no market crowd
  - *(request_text, not shown: Biscuit, nice and clear, darling!)*
- **Farmer Bastien**: a picture of Duchess for the fair, nice and clear
  - *(request_text, not shown: A picture of Duchess. If your box can manage it.)*
- **Mimi & Momo**: a family picture of both twins, nice and clear
  - *(request_text, not shown: A family picture! Both of us! Right now!)*
- **Mayor Bouffant**: his speech picture with nobody in front of him
  - *(request_text, not shown: Only me, the festival behind me, nobody in front!)*
- **Ondine**: one picture with both of her poses in it
  - *(request_text, not shown: Draw me dancing twice in one picture!)*
