# All game text

Every tutorial card, dialogue line and quest log line in the game, in story order (title screen and credits left out).
Generated from the source files; edit the files listed under each heading, not this list. 310 tutorial and dialogue lines.
Format: **Speaker** *(mood)*: text. No mood = the speaker's first portrait. ⚠ = something to look at.

⚠ Mayor Bouffant and Ondine have no portrait art in speakers.json yet, so all their lines show without a picture.

## 1. Tutorial cards

### Opening, after the first box pick-up (`levels/opening_director.gd`, INTRO_PAGES)

1. *[raise.png]* Right-click to raise the box. Now you're looking through its little hole.
2. *[photo.png]* Hold left-click to let the light in, and let go after about 3 seconds. Whatever stays still comes out sharp; whatever moves fades away. (The cactus stayed. Biscuit wandered off.)
3. *[peek.png]* Press E to peek at your photo. Take as many as you like: the newest one stays in the box.

### Opening, the exposure bar (`levels/opening_director.gd`, METER_TEXT)

1. *[no picture]* That bar isn't a button: it shows how long you held. Too short comes out too dark, too long comes out washed out. Every client likes a different amount, so aim for "good".

### Double exposure, after Ondine's intro (`characters/ondine.gd`, TUTORIAL)

1. *[double_1.png]* Ondine wants to be in one picture twice. The box can do it: two moments on the same plate.
2. *[double_2.png]* Raise the box and hold left-click while she holds her first pose. Let go as soon as she starts to twirl.
3. *[double_3.png]* Now the plate waits for more ("E  Develop  (left-click adds more)"). Don't press E yet, and keep the box raised: lowering it develops the plate too.
4. *[double_4.png]* When she stops in her second pose, hold left-click again. Both holds add up on one plate, so aim for "good" in total.
5. *[double_5.png]* Then press E to develop and peek. Two Ondines, one plate: hand it to her with F.

## 2. Dialogue

Client keys: intro → hint → (given) → happy / unhappy_* / funny on hand-over → after.

## Opening — the cabin

### Opening (`data/dialogue/opening.json`)

#### `wake` — waking up in the cabin
- **Gaston** *(idle)*: Mmf. Morning already.
- **Gaston** *(thinking)*: Now then. What does an old man do with a whole day? Fix the chair? Feed the birds? Fix the chair again?

#### `box_found` — finding the box
- **Gaston** *(hands_crossed)*: Hm? What's this on my workbench... A box. With a little hole in the front.
- **Gaston** *(hands_crossed)*: Did I build this? I must have. It has my bad nails in it.

#### `plate_found` — finding the plates
- **Gaston** *(hands_out)*: There's a plate inside. And there's... a picture on it?!
- **Gaston** *(hands_out)*: That's my fireplace! Every brick! Clear as day!
- **Gaston** *(hands_crossed)*: The box sat open all night, and nothing in here moved. So it drew the room. By itself.
- **Gaston** *(hands_out)*: Well, box. Let's see if you can do it again, with me watching this time.

#### `first_photo` — after the first photo
- **Gaston** *(hands_out)*: It captured the cactus! Every spine! Look at that!
- **Gaston** *(hands_crossed)*: But where did the cat go?! Biscuit was right there. Now she's... a little cloud.
- **Gaston** *(hands_crossed)*: The cactus held still. Biscuit didn't. So the box keeps what stays, and forgets what wanders.

#### `first_photo_miss` — first photo missed the cactus
- **Gaston** *(hands_crossed)*: Hmm. Not much of a cactus in that one.
- **Gaston** *(hands_out)*: Again, box. Point at the cactus, hold the shutter for about three seconds, then let go.

#### `door_not_yet` — trying the door too early
- **Gaston** *(hands_crossed)*: Not really the time to head outside. I feel like I have something to do first...

#### `margot` — Margot at the door
- **Margot**: Grandpa? What's that? Is that your cactus? On a PLATE?
- **Gaston** *(hands_out)*: Margot! Where did you come from? How long have you been standing there?
- **Margot**: Long enough. The door was open. Grandpa, that's better than a painting! Is that a ghost?
- **Gaston** *(hands_crossed)*: That's Biscuit. She wouldn't sit still.
- **Margot**: People need to see this. All of them. I'm booking the town hall. An exhibition!
- **Gaston** *(hands_out)*: An exhibition? Of what? I have one cactus, half a cat, and a picture of my fireplace.
- **Margot**: So take more! Portraits of the whole town. Get your magic box ready, the show is in three days.
- **Margot**: Go to the square, Grandpa. Start with the statue man. I'll tell everyone you're coming!
- **Gaston** *(hands_crossed)*: Three days. Hm. Well, box... you heard her. Let's go to work.

## Chapter 1 — the square

### Chapter 1 story (`data/dialogue/chapter1.json`)

#### `arrive` — arriving in the square
- **Gaston** *(idle)*: I need to take some test photos of the locals.

#### `vermillon` — Sir Vermillon scene
- **Sir Vermillon** *(palms_out)*: Well, well! Old Gaston and his little wooden box. Everyone, come and look!
- **Sir Vermillon** *(idle)*: A grey smudge on a plate. THAT is your art? I paint kings, monsieur.
- **Gaston** *(hands_crossed)*: Your kings had to sit for six weeks. Mine sat for five seconds.
- **Sir Vermillon** *(grumpy_eyes_open)*: A toy for fools! No machine will ever replace the artist's hand. Never. Ha. Ha ha.
- **Sir Vermillon** *(grumpy)*: I show my paintings that same night, right across the street from your little 'exhibition'. We shall see where the town goes.
- **Sir Vermillon** *(palms_out)*: Ta-ta, box man!

#### `end` — chapter end
- **Margot**: Grandpa! Don't listen to that peacock. Did you see his hands shaking? He's scared of your box!
- **Gaston** *(hands_out)*: Three photographs, three happy customers. And not one plate turned to milk.
- **Margot**: Tomorrow, the market and the farm. Two days left. The exhibition WILL happen, Grandpa. I promise.

### Bernard the Bronze (`data/dialogue/bernard.json`)

#### `intro` — first talk, starts the job
- **Bernard the Bronze**: ...
- **Gaston** *(idle)*: Excuse me, sir? Are you... alive?
- **Bernard the Bronze**: Alive? I am ART. Bernard the Bronze. I have not moved since Tuesday.
- **Bernard the Bronze**: Your little box. Margot says it catches what holds still. Then catch my art!
- **Bernard the Bronze**: Only me. No pigeons, no gawkers. They ruin everything by existing.
- **Gaston** *(hands_out)*: Hold still, then. Pigeons never do. Maybe that's the trick...

#### `hint` — talking again before the photo is right
- **Gaston** *(hands_crossed)*: Bernard stays put. Everyone else wanders. If I keep the box open long enough, maybe the wanderers fade away.
- **Gaston** *(hands_crossed)*: But not too long, or the plate turns to milk.

#### `happy` — hand-over: good photo
- **Bernard the Bronze**: Magnificent. Not a single pigeon. Just me, and my perfect stillness.
- **Bernard the Bronze**: Hang it somewhere tall. People should look UP at it.

#### `after` — talking again after the good photo
- **Bernard the Bronze**: ...
- **Bernard the Bronze**: I am still holding still. For the photograph. In spirit.
- **Bernard the Bronze**: When people see it they will say: there is a man who did not move. You gave me that, box man. A small bow. Very small. Art must not wobble.

#### `unhappy` — hand-over: bad photo (generic)
- **Bernard the Bronze**: No, no, no. This is not art. Try again, box man.

#### `unhappy_too_dark` — hand-over: photo too dark
- **Bernard the Bronze**: Is this a photograph of the night? Where is my glorious bronze?
- **Gaston** *(hands_crossed)*: Too quick. The box needs more time to drink the light.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Bernard the Bronze**: It's... a fog. A blank, milky fog. Am I a ghost of fog?
- **Gaston** *(hands_crossed)*: Too long. The light flooded the plate.

#### `unhappy_passersby_visible` — hand-over: passersby left in the photo
- **Bernard the Bronze**: Who is THAT? Some fool is standing in my masterpiece!
- **Gaston** *(hands_crossed)*: Someone held still too. I need people moving, or out of the shot.

#### `unhappy_bernard_missing` — hand-over: bernard not in the photo
- **Bernard the Bronze**: A lovely photo of the square. Where. Is. Bernard.

#### `funny` — hand-over: subject came out see-through
- **Bernard the Bronze**: Why am I see-through?! I am BRONZE, not glass!
- **Gaston** *(hands_out)*: Did you... scratch your nose?
- **Bernard the Bronze**: ...Perhaps a small scratch. Once. Silence.

#### `retry` — ⚠ UNUSED (old plate limit, removed in T-317)
- **Gaston** *(hands_out)*: Out of plates. Back to the cabin for fresh ones...
- **Bernard the Bronze**: I will wait. Waiting is my art.

### Babette (`data/dialogue/babette.json`)

#### `intro` — first talk, starts the job
- **Babette** *(waving)*: Oh! Monsieur Gaston! Is that the famous picture box? Margot told everyone!
- **Babette**: Could you make a picture of my shop sign? Just the sign. And the shop. Lovely and empty.
- **Babette**: A shop full of people looks so... cheap. Everyone knows the best bakeries are mysterious.
- **Gaston** *(hands_out)*: Your customers never stop coming and going, Babette.
- **Babette**: I know! Isn't it terrible? Oh, a customer! Excuse me!

#### `hint` — talking again before the photo is right
- **Gaston** *(hands_crossed)*: They pop in and out like cuckoo birds. Hold the box open long enough and they'll smear away...
- **Gaston** *(hands_crossed)*: ...but this sign is pale paint. Too long and it melts into milk. Quicker than with Bernard.

#### `happy` — hand-over: good photo
- **Babette**: Look at it! Not a soul in sight! It looks so exclusive!
- **Babette** *(giving_croissant)*: Take a croissant. Take two. Don't tell anyone where you got them.

#### `after` — talking again after the good photo
- **Babette** *(waving)*: Monsieur Gaston! My photograph is in the window now. Nobody can see in past it. Perfect.
- **Babette**: Three ladies asked who made it. I said a mysterious stranger. That's you. You're welcome.
- **Babette** *(giving_croissant)*: Here, one for the road. Hide it in your coat.

#### `unhappy` — hand-over: bad photo (generic)
- **Babette**: Hmm. Not quite. Try again, dear?

#### `unhappy_too_dark` — hand-over: photo too dark
- **Babette**: Is my bakery closed in this one? It looks closed. Forever.
- **Gaston** *(hands_crossed)*: Too quick. The box needs a little longer.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Babette**: It's all flour! My sign is just... flour!
- **Gaston** *(hands_crossed)*: Too long. Pale paint fades fast.

#### `unhappy_customers_visible` — hand-over: customers left in the photo
- **Babette**: Who is that, standing right at my door? Now everyone will think I'm POPULAR.
- **Gaston** *(hands_crossed)*: Someone stood still. I need them moving, or inside.

#### `unhappy_shop_sign_missing` — hand-over: shop_sign not in the photo
- **Babette**: Lovely sky. Where's my sign?

#### `retry` — ⚠ UNUSED (old plate limit, removed in T-317)
- **Gaston** *(hands_out)*: Out of plates again. Back for fresh ones.
- **Babette** *(giving_croissant)*: Take a pastry for the road!

### Jules and Amélie (`data/dialogue/newlyweds.json`)

#### `intro` — first talk, starts the job
- **Jules** *(hand_out)*: Um... excuse me, sir? Sorry. Are you the man with the picture box?
- **Amélie**: We were married this morning! We want a portrait, a real one, to hang over the fireplace!
- **Jules**: Amélie, darling... I think you have to stand still for it.
- **Amélie**: I AM standing still! I'm just... very happy! Oh, look, a pigeon!
- **Gaston** *(hands_crossed)*: Hmm. Jules is a rock. Amélie is a hummingbird.

#### `hint` — talking again before the photo is right
- **Gaston** *(hands_crossed)*: She keeps looking around the garden. Maybe there's something here that would make her stop and smile...
- **Jules** *(hand_out)*: She, um... she does love flowers. I saw one growing by the fence, near the garden wall.

#### `given` — after you give them the item
- **Amélie** *(holding_flower)*: For me? Oh... it's beautiful.
- **Jules** *(smiling)*: Look at that. Not a single wiggle.
- **Gaston** *(hands_out)*: Quick, before the hummingbird comes back. Hold still!

#### `happy` — hand-over: good photo
- **Amélie** *(holding_flower)*: That's us! That's really us! Jules, we're FOREVER!
- **Jules** *(smiling)*: Thank you, sir. Really. We'll hang it over the fireplace. Above the clock.

#### `after` — talking again after the good photo
- **Amélie** *(holding_flower)*: Monsieur! We keep looking at it. Jules has looked at it nine times.
- **Jules** *(smiling)*: Ten. Sorry. It's just... we look so calm. We've never looked calm in our lives.
- **Amélie** *(holding_flower)*: When we're old and wrinkly, we'll still have this morning. Thank you.

#### `unhappy` — hand-over: bad photo (generic)
- **Jules**: It's... almost us. Sorry. Could we try again?

#### `unhappy_amelie_missing` — hand-over: amelie not in the photo
- **Amélie**: Where am I?! I'm just a smudge next to Jules!
- **Jules** *(smiling)*: A very happy smudge, darling.
- **Gaston** *(hands_crossed)*: She has to stop wiggling first. Something to hold her attention, maybe.

#### `unhappy_jules_missing` — hand-over: jules not in the photo
- **Amélie**: Jules! You moved! You NEVER move!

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
- **Gaston** *(idle)*: Day two. Margot left a note under the door before the sun was up.
- **Gaston** *(thinking)*: "Auntie Minou, by the fish stall: a portrait of her cat. Farmer Bastien, up the path past the green: his goat. And the twins. You'll hear them."
- **Gaston** *(hands_out)*: Cats, goats and children. None of them famous for sitting still. Well, box, let's see what you can do.

#### `sabotage` — Vermillon's gate sabotage
- **Sir Vermillon** *(palms_out)*: Well, well. Monsieur Gaston, bribing a poor penned goat with carrots, for the sake of your toy box?
- **Sir Vermillon** *(idle)*: A true artist lets his subject roam free. Allow me.
- **Gaston** *(hands_out)*: Sir Vermillon, no, don't open th-

#### `shut_out` — walking into the shut gate
- **Gaston** *(hands_crossed)*: Oh, bother. Duchess is still out in the yard, and I've shut her out.
- **Gaston** *(thinking)*: I'll open the gate and let her back in. Once she's inside, I can close it.

#### `sabotage_after` — after the sabotage
- **Gaston** *(hands_crossed)*: He let her out! That peacock let her out!
- **Gaston** *(thinking)*: Well, I still have the carrot. If I lay it just inside the fence, she'll come back in for it.
- **Gaston** *(thinking)*: Then I shut the gate behind her. Quickly, this time.

#### `end` — chapter end
- **Margot**: Grandpa! GRANDPA! Everyone at the market is talking about you!
- **Margot**: Auntie Minou showed Biscuit's picture to the whole fish stall. Bastien says it's a 'fine box'. BASTIEN!
- **Gaston** *(hands_out)*: And Vermillon? He let the goat out, you know.
- **Margot**: He's telling people your pictures are witchcraft. So now they ALL want one.
- **Margot**: Even the Mayor! He wants his portrait at the festival tomorrow night. With the whole town behind him.
- **Gaston** *(hands_crossed)*: The whole town. Moving about. At night.
- **Margot**: And then the exhibition! One more day, Grandpa. You can do it.

### Auntie Minou (`data/dialogue/minou.json`)

#### `intro` — first talk, starts the job
- **Auntie Minou**: Gaston! Gaston, darling! Have you seen my Biscuit? Of course you have, everyone has, she's magnificent.
- **Auntie Minou**: Margot says your box makes pictures. I want one of Biscuit. Biscuit alone. Biscuit, nice and clear!
- **Auntie Minou**: None of these market people in it, mind. They'd only spoil her.
- **Gaston** *(hands_crossed)*: Biscuit never sits still. In the box she'll be a little cloud again...

#### `hint` — talking again before the photo is right
- **Gaston** *(thinking)*: Biscuit only stops for one thing: food. The fish stall has a fish on its crate.
- **Gaston** *(thinking)*: If I put it down on the street near Auntie Minou, Biscuit should sit and eat. Then a long shot, so the crowd smears away.

#### `happy` — hand-over: good photo
- **Auntie Minou**: Oh! OH! Look at her whiskers! Every single one!
- **Auntie Minou**: Biscuit, darling, you're going to be in an EXHIBITION.

#### `after` — talking again after the good photo
- **Auntie Minou**: Gaston, darling! I've shown Biscuit's picture to the baker, the fishmonger and the priest.
- **Auntie Minou** *(head_scratch)*: Biscuit pretended not to care. But she's been sitting by it all morning. Admiring herself.
- **Auntie Minou**: You've made a cat very vain, Gaston. Thank you!

#### `unhappy` — hand-over: bad photo (generic)
- **Auntie Minou** *(head_scratch)*: Hmm. That isn't Biscuit's best side. She has only best sides. Try again.

#### `unhappy_too_dark` — hand-over: photo too dark
- **Auntie Minou** *(head_scratch)*: Why is it night? Biscuit doesn't go out at night. Well. She does. But not in pictures.
- **Gaston** *(hands_crossed)*: Too quick. The box needs longer.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Auntie Minou**: She's all washed out! Biscuit is not a cloud, Gaston. She is a CAT.
- **Gaston** *(hands_crossed)*: Too long. Not quite so long.

#### `unhappy_market_crowd_visible` — hand-over: market crowd left in the photo
- **Auntie Minou** *(head_scratch)*: Who is that person? Why are they standing in Biscuit's picture?
- **Gaston** *(hands_crossed)*: Someone stood still in the crowd. A little longer and they'd have faded.

#### `unhappy_biscuit_missing` — hand-over: biscuit not in the photo
- **Auntie Minou**: Lovely cobbles. Where is my cat?
- **Gaston** *(thinking)*: Biscuit wandered off. She needs a reason to stay put.

#### `funny` — hand-over: subject came out see-through
- **Auntie Minou**: Biscuit is a GHOST! Gaston, what did you do to her?!
- **Gaston** *(hands_crossed)*: She moved. She needs a reason to sit still. Something to eat, maybe.

### Farmer Bastien (`data/dialogue/bastien.json`)

#### `intro` — first talk, starts the job
- **Farmer Bastien**: Hm. You're the one with the magic box. Margot won't stop talking about it.
- **Farmer Bastien**: Magic. Pah. A box is for carrots.
- **Farmer Bastien**: But if it makes pictures, make one of Duchess. Best goat in the valley. She'll win the fair, and the fair wants a photograph.
- **Gaston** *(hands_crossed)*: She does seem... busy.
- **Farmer Bastien**: Busy? She's a goat. Goats don't stand still for anybody.

#### `hint` — talking again before the photo is right
- **Gaston** *(thinking)*: At least she's shut in the pen. But she won't stop pacing.
- **Gaston** *(thinking)*: Something to keep her busy... There are carrots in the vegetable field past the pen. I'll bring one to the gate.

#### `happy` — hand-over: good photo
- **Farmer Bastien**: ...Hm.
- **Farmer Bastien**: That's her. Every hair. Look at that beard.
- **Farmer Bastien**: Don't tell Margot I said so, but that's a fine box.

#### `after` — talking again after the good photo
- **Farmer Bastien**: Hm. Still here?
- **Farmer Bastien**: Duchess looked at the picture this morning. Then she ate the corner. Means she likes it.
- **Farmer Bastien**: ...Thank you. There. Said it once. Don't make me say it again.

#### `unhappy` — hand-over: bad photo (generic)
- **Farmer Bastien**: That's no prize photo. Again.

#### `unhappy_too_dark` — hand-over: photo too dark
- **Farmer Bastien**: Is that a goat or a coal sack?
- **Gaston** *(hands_crossed)*: Too quick. The box needs longer.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Farmer Bastien**: She looks like a sheep. A pale, sad sheep.
- **Gaston** *(hands_crossed)*: Too long. Not quite so long.

#### `unhappy_duchess_missing` — hand-over: duchess not in the photo
- **Farmer Bastien**: Very nice fence. Where's my goat?
- **Gaston** *(thinking)*: She wandered out of the picture. Shut her in, then give her a reason to stay put.

#### `funny` — hand-over: subject came out see-through
- **Farmer Bastien**: She's see-through! You've made my goat a ghost!
- **Farmer Bastien**: ...Pah. Magic boxes.
- **Gaston** *(hands_crossed)*: She kept moving. Something to eat would hold her still.

### Mimi and Momo (`data/dialogue/twins.json`)

#### `intro` — first talk, starts the job
- **Mimi**: Is that the MAGIC BOX? Momo, it's the magic box!
- **Momo**: Make a picture of us! A family one! Maman wants one for the mantelpiece!
- **Mimi**: Both of us! Together! Go!
- **Gaston** *(hands_crossed)*: You'd have to stand still for a few seconds.
- **Momo**: We can do that! Watch!
- **Gaston** *(hands_crossed)*: ...They're already gone.

#### `hint` — talking again before the photo is right
- **Gaston** *(thinking)*: Nothing stops these two. Except, perhaps, something sweet.
- **Gaston** *(thinking)*: The pastry stall at the top of the market, by the green, had cupcakes. Children sit down to eat cake. Mostly.

#### `given` — after you give them the item
- **Mimi** *(looking_at_cupcake)*: CUPCAKE!
- **Momo** *(holding_cupcake)*: Sit, sit, sit, we have to sit for cake!
- **Gaston** *(hands_out)*: Now. Quick, while they're eating.

#### `happy` — hand-over: good photo
- **Mimi**: That's US! Momo, that's us!
- **Momo**: I look like a grown-up! A small grown-up!
- **Mimi**: Maman will cry. Maman cries at everything. Thank you, Monsieur Gaston!

#### `after` — talking again after the good photo
- **Mimi**: Monsieur Gaston! Maman cried! Like we said!
- **Momo**: Then she laughed. Then she cried again. Then she put it on the mantelpiece and told us not to touch it.
- **Mimi**: We touched it a little. Thank you for the picture!

#### `unhappy` — hand-over: bad photo (generic)
- **Momo**: Where are we? Is that us? I can't tell!

#### `unhappy_too_dark` — hand-over: photo too dark
- **Mimi**: It's all dark! Did we do it at night?
- **Gaston** *(hands_crossed)*: Too quick. The box needs longer.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Momo**: We're all white! Like flour! Like CAKE!
- **Gaston** *(hands_crossed)*: Too long. A little shorter.

#### `unhappy_mimi_missing` — hand-over: mimi not in the photo
- **Mimi**: Where's ME? I want to be in it!
- **Gaston** *(thinking)*: Both of them have to sit still at the same time. Something sweet might do it.

#### `unhappy_momo_missing` — hand-over: momo not in the photo
- **Momo**: Where's ME? Mimi is hogging the picture!
- **Gaston** *(thinking)*: Both of them have to sit still at the same time. Something sweet might do it.

#### `funny` — hand-over: subject came out see-through
- **Mimi**: We're GHOSTS! Momo, we're GHOSTS!
- **Momo**: Wooooo! Do another one! Do another one!
- **Gaston** *(hands_crossed)*: They need to sit still. Something sweet, perhaps.

## Chapter 3 — the festival

### Chapter 3 story (`data/dialogue/chapter3.json`)

#### `arrive` — arriving at the festival
- **Gaston** *(idle)*: Day three. The festival is tonight, and the exhibition is tomorrow.
- **Gaston** *(thinking)*: The Mayor wants his portrait with the whole town behind him. Everyone moving about, at night...
- **Gaston** *(hands_out)*: Well, box. One more day. Let's find out who else wants a picture.

#### `gather` — everyone gathers for the group photo
- **Mayor Bouffant**: Citizens! Friends! Voters! Everyone, to the stage!
- **Mayor Bouffant**: Monsieur Gaston will now make one picture of our whole town. Tonight. In one go!
- **Gaston** *(thinking)*: ...Will I? Everyone I've photographed, all at once.

#### `vermillon` — Sir Vermillon scene
- **Sir Vermillon** *(palms_out)*: The whole town in one picture? With that toy? Oh, this I must see.
- **Sir Vermillon** *(idle)*: Look at them, Gaston. Twitching, fidgeting, chasing cats. Not one of them can hold still for a sneeze.
- **Gaston** *(hands_crossed)*: They held still for me before. Each one has their reason to.
- **Sir Vermillon** *(grumpy_eyes_open)*: Then do it. In front of everyone. And when it comes out a grey ghost soup...
- **Sir Vermillon** *(grumpy)*: ...tomorrow the whole town sees my paintings instead. Ta-ta, box man.

#### `after_photo` — after the group photo
- **Margot**: Grandpa! You did it! The whole town, and not one ghost!
- **Margot**: This one goes right in the middle of the exhibition tomorrow. Let Vermillon top THAT.
- **Gaston** *(hands_out)*: Hm. Not bad for a box with a hole in it.

### Mayor Bouffant (`data/dialogue/mayor.json`)

#### `intro` — first talk, starts the job
- **Mayor Bouffant**: Ahem. AHEM. Citizens! Friends! Voters!
- **Gaston** *(idle)*: Mayor Bouffant? Margot said you wanted a portrait.
- **Mayor Bouffant**: Ah, the box man. Yes! Me, at the height of my speech, the festival glowing behind me.
- **Mayor Bouffant**: Only me. Nobody in front. Not one head, not one hat. I will not be upstaged by a hat.
- **Mayor Bouffant**: I shall hold my speech pose. I have practised it. For years.
- **Gaston** *(thinking)*: He'll hold still up there. The crowd won't. And it's getting dark...

#### `hint` — talking again before the photo is right
- **Gaston** *(hands_crossed)*: People keep walking between me and the stage. If they keep moving, a long exposure should wash them out.
- **Gaston** *(hands_crossed)*: It's dusk, too. The box will want more time than it did in daylight.

#### `happy` — hand-over: good photo
- **Mayor Bouffant**: Splendid! Me, the stage, the lights. Not a single hat. This goes in the town hall.
- **Mayor Bouffant**: Bigger than the bronze fellow's, of course.

#### `after` — talking again after the good photo
- **Mayor Bouffant**: Ah! The box man! The town's finest artist, after me!
- **Mayor Bouffant**: I have shown the portrait to the whole council. Twice. Some of them twice more.
- **Mayor Bouffant**: I'll put your name on a little plaque under it. Very small letters. My name, very big.

#### `unhappy` — hand-over: bad photo (generic)
- **Mayor Bouffant**: No, no. This won't do. A mayor deserves better. Again!

#### `unhappy_too_dark` — hand-over: photo too dark
- **Mayor Bouffant**: Is that me, or a chimney at midnight?
- **Gaston** *(hands_crossed)*: Too quick for this light. The evening needs a longer exposure.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Mayor Bouffant**: I'm all... white. Like a ghost at noon. Do I look ill to you?
- **Gaston** *(hands_crossed)*: Too long. Even at dusk the plate can drown.

#### `unhappy_festival_crowd_visible` — hand-over: festival crowd left in the photo
- **Mayor Bouffant**: Who is THAT standing in front of me? Upstaged! In my own speech!
- **Gaston** *(hands_crossed)*: Someone stopped right in the shot. They have to keep walking for the plate to lose them.

#### `unhappy_mayor_missing` — hand-over: mayor not in the photo
- **Mayor Bouffant**: A fine stage. A fine crowd. And where, precisely, is the Mayor?

#### `funny` — hand-over: subject came out see-through
- **Mayor Bouffant**: Why am I see-through?! People will say I have no substance!
- **Gaston** *(hands_out)*: Did you wave at someone, mid-speech?
- **Mayor Bouffant**: ...A voter. One must wave at voters.

### Ondine (`data/dialogue/ondine.json`)

#### `intro` — first talk, starts the job
- **Ondine**: La la la... oh! A camera box! Are you here for the dancing?
- **Gaston** *(idle)*: I'm here for anyone who wants a picture.
- **Ondine**: Then I want TWO. No, one! One picture, with me dancing twice in it.
- **Ondine**: My first pose, here. My second pose, over there. And all the twirling in between, but nobody needs to see that.
- **Gaston** *(thinking)*: She holds still in each pose, then spins across. The box can keep a plate waiting now...

#### `hint` — talking again before the photo is right
- **Gaston** *(hands_crossed)*: Catch her first pose, let go while she twirls, then click again for the second. Same plate.
- **Gaston** *(hands_crossed)*: If I hold the shutter through the twirl, it all smears into nothing.

#### `happy` — hand-over: good photo
- **Ondine**: Two of me! Look at us! We're a duet!
- **Ondine**: I'll dance for your exhibition tomorrow. Both of me will.

#### `after` — talking again after the good photo
- **Ondine**: La la la... the duet man!
- **Ondine**: I look at your picture and I see both of me, and I forget I ever twirled at all. Like magic.
- **Ondine**: Next time I'll dance THREE times. No, don't make that face. Thank you, really!

#### `unhappy` — hand-over: bad photo (generic)
- **Ondine**: Hmm, no. That's not the dance I danced. Again!

#### `unhappy_too_dark` — hand-over: photo too dark
- **Ondine**: Am I dancing in a cupboard? It's so dark!
- **Gaston** *(hands_crossed)*: Not enough light on the plate. Both poses together need more time.

#### `unhappy_washed_out` — hand-over: photo washed out
- **Ondine**: Everything's white! Did I dance into a cloud?
- **Gaston** *(hands_crossed)*: Too long. I should only open the box while she holds a pose.

#### `unhappy_ondine_pose1_missing` — hand-over: ondine_pose1 not in the photo
- **Ondine**: Only once? Where's my first pose? The pretty one, by the start!

#### `unhappy_ondine_pose2_missing` — hand-over: ondine_pose2 not in the photo
- **Ondine**: Only once? I said TWICE! Where's my second pose?
- **Gaston** *(hands_out)*: Right. Let go while she twirls, then click again when she stops.

#### `funny` — hand-over: subject came out see-through
- **Ondine**: Why am I see-through?! I'm a ghost! A dancing ghost!
- **Ondine**: ...Actually, that's a little bit lovely. But no. Again!
- **Gaston** *(hands_crossed)*: The twirl got into the plate. Only the poses, not the spinning.

### Finale guests (`data/dialogue/finale.json`)

Per guest: `<name>` while fidgeting, `<name>_calm` the moment they calm down, `<name>_still` talking again once calm.

#### `all_calm` — everyone is calm
- **Gaston** *(hands_out)*: That's everyone. Right then... HOLD STILL A MINUTE!

#### `bernard` — fidgeting
- **Bernard the Bronze**: A crowd! A real crowd! I can't decide which way to stand!

#### `bernard_calm` — just calmed
- **Gaston** *(hands_out)*: Bernard. The statue pose.
- **Bernard the Bronze**: ...Bronze. Unmoving. Magnificent.

#### `bernard_still` — talking again once calm
- **Bernard the Bronze**: Shh. Statues don't talk.

#### `babette` — fidgeting
- **Babette**: My hands won't keep still without something in them! Where's a croissant when you need one?

#### `babette_calm` — just calmed
- **Babette** *(giving_croissant)*: Ah. A croissant. Now I'm calm. Mostly.

#### `babette_still` — talking again once calm
- **Babette**: Don't make me laugh, I'll drop it.

#### `jules` — fidgeting
- **Jules**: Amélie can't stand still in a crowd. Do you... maybe have a flower? Like last time?

#### `jules_still` — talking again once calm
- **Jules** *(smiling)*: She's smiling. I'm not moving an inch.

#### `amelie` — fidgeting
- **Amélie**: So many people! Where do I put my hands?

#### `amelie_calm` — just calmed
- **Amélie** *(holding_flower)*: A flower! Oh, Jules. All right. I can hold still now.

#### `amelie_still` — talking again once calm
- **Amélie** *(holding_flower)*: Still as a picture.

#### `minou` — fidgeting
- **Auntie Minou** *(head_scratch)*: Biscuit won't sit for anyone tonight! A fish, Monsieur Gaston. She'd sit for a fish.

#### `minou_calm` — just calmed
- **Auntie Minou**: There, my darling. On my lap. Now we're both perfect.

#### `minou_still` — talking again once calm
- **Auntie Minou**: Biscuit says hurry up.

#### `biscuit` — fidgeting
- **Gaston** *(thinking)*: Biscuit won't settle. Minou knows what she likes.

#### `biscuit_still` — talking again once calm
- **Gaston** *(idle)*: Curled up on Minou's lap. Good cat.

#### `bastien` — fidgeting
- **Farmer Bastien**: Duchess is too excited. Pin her prize ribbon on and she'll stand proud. Here, take it.

#### `bastien_busy` — busy
- **Farmer Bastien**: Hands full, box man? Come back for Duchess's ribbon when they're empty.

#### `bastien_still` — talking again once calm
- **Farmer Bastien**: Look at her. A prize goat. Don't tell her I said so.

#### `duchess` — fidgeting
- **Gaston** *(thinking)*: Duchess won't stand still. Bastien has something for her.

#### `duchess_calm` — just calmed
- **Gaston** *(hands_out)*: There. A prize goat, standing proud.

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
- **Gaston** *(hands_out)*: Your speech pose, Mayor. Just as before.
- **Mayor Bouffant**: Citizens! Friends! Hold... still...

#### `mayor_still` — talking again once calm
- **Mayor Bouffant**: Mid-word. Like a true statesman.

#### `ondine` — fidgeting
- **Ondine**: Music, lights, a crowd... I can't stop twirling.

#### `ondine_calm` — just calmed
- **Gaston** *(hands_out)*: Your second pose, Ondine. Hold it for me?
- **Ondine**: For you, monsieur. Just this once.

#### `ondine_still` — talking again once calm
- **Ondine**: Holding. Beautifully.

## 3. Quest log

The card in the corner: a goal (title) and its lines, ticked when done.

### Opening (`levels/opening_director.gd`)

- **Goal: Find out what the box does**
  - Look around: something's on the workbench (WASD to walk, Shift to hurry, F to look)
  - Raise the box (right-click)
  - Point at the cactus and hold left-click for about 3 seconds
  - Peek at the photo (E)
  - Try again: keep the cactus in view and hold left-click for about 3 seconds
- **Goal: Head to town**
  - Go out the front door and follow the forest path

### Chapter goals (`chapter_director.gd` exports in the level scenes)

The goal shows with a counter, e.g. "… (1/3)"; the done title replaces it when the chapter is complete.

- Goal: Find three clients to test out the magic box *(bernard_square.tscn)*
- Goal: Find three last clients at the festival *(bernard_square.tscn)*
- Done: Day One done! The exhibition is in two days. *(bernard_square.tscn)*
- Hidden line (shows "???" until the other clients are done): The whole town: one photo of everyone in the festival square *(bernard_square.tscn)*
- Goal: Find three more clients for the exhibition *(market.tscn)*
- Done: Day Two done! The exhibition is tomorrow. *(market.tscn)*
- Line (finale, once every guest is calm): Everyone's still: hold the shutter on them for three seconds *(levels/finale.gd)*

### Client lines (`jobs/<client>.tres`)

Shown as "display_name: quest_text" once you've met the client. request_text is only shown if quest_text is empty, so today it is never shown.

- **Bernard the Bronze**: a photo of him with no passersby in it
  - *(request_text, not shown: Capture my art! Only me, no pigeons, no gawkers.)*
- **Babette**: her shop sign, with no customers in the photo
  - *(request_text, not shown: My shop sign, with NO customers! A crowd makes it look cheap.)*
- **Jules & Amélie**: a wedding portrait of both of them, nice and clear
  - *(request_text, not shown: Our wedding portrait! Both of us, nice and clear.)*
- **Auntie Minou**: a portrait of Biscuit, nice and clear, with no market crowd
  - *(request_text, not shown: Biscuit, nice and clear!)*
- **Farmer Bastien**: a prize photo of Duchess, standing nice and clear
  - *(request_text, not shown: A prize photo of Duchess. If your box can manage it.)*
- **Mimi & Momo**: one family photo of both twins, nice and clear
  - *(request_text, not shown: A family photo! Both of us! Right now! Faster!)*
- **Mayor Bouffant**: his speech portrait with nobody in front of him
  - *(request_text, not shown: Only me, the festival behind me, nobody in front!)*
- **Ondine**: one picture with both of her poses in it
  - *(request_text, not shown: Show me dancing twice in one picture!)*
