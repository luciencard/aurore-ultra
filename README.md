# Aurore Ultra

![Aurore Ultra](docs/8-water-sunset.jpg)

🎬 **Video:** https://youtu.be/rpBPbICNfrI
📥 **Download:** [Modrinth](https://modrinth.com/shader/aurore-ultra)
📖 **Wiki:** [github.com/luciencard/aurore-ultra/wiki](https://github.com/luciencard/aurore-ultra/wiki)

**[Français](#-français)** · **[English](#-english)**

---

## 🇫🇷 Français

**Aurore Ultra** est le shader le plus réaliste de la famille Aurore. C'est un shader **lourd**, fait pour les grosses cartes graphiques : environ **30 FPS avec une RTX 5070** (profil Ultra, mesuré en 2560×1300) et **60 FPS avec une RTX 5090**. Pour les PC modestes, prenez plutôt [Aurore Shaders](https://modrinth.com/shader/aurore-shaders).

### Ce qu'il fait
- ☀️ **Ciel physique** : la couleur du ciel est calculée comme dans la vraie atmosphère (bleu le jour, orange et rose au lever et au coucher).
- ☁️ **Nuages en 3D** qui avancent avec le vent, s'éclairent par en dessous au coucher du soleil et font de l'ombre au sol.
- 🌙 **Lune avec ses phases**, **étoiles** qui scintillent et tournent dans la nuit, **voie lactée**, **aurores boréales** au nord.
- 🌋 **Lave lisse et vivante** (nouveau en 1.1) : plus de gros pixels, une croûte sombre qui craque sur de la lave brillante qui coule lentement, comme l'eau.
- 🌊 **Vraies vagues** (nouveau en 1.1) : la surface de l'eau monte et descend vraiment. Calme par beau temps, plus grosse sous la pluie, **grosses vagues avec de l'écume** pendant l'orage. Elles avancent dans le sens du vent.
- 🌊 **Énormes vagues au large** (nouveau en 1.2) : sous la pluie, la mer au loin se soulève en grandes vagues longues, jusqu'à 3 blocs pendant l'orage, avec de l'écume. Seulement sur l'eau au niveau de la mer (océans, rivières) ; l'eau près de vous reste calme.
- 🌊 **Eau réaliste** : vagues, reflets de tout le paysage, l'eau qui déforme le fond, couleur qui fonce avec la profondeur, **reflets de lumière au fond de l'eau**, éclat du soleil sur les vagues, vue sous l'eau avec rayons de lumière.
- 🌳 **Arbres et herbes animés** : les arbres se balancent, les feuilles frémissent, l'herbe et les fleurs plient avec des rafales de vent (plus fort sous la pluie). Les ombres bougent aussi.
- 🌑 **Ombres douces** comme le vrai soleil : nettes près de l'objet, floues plus loin. Petites ombres dans les coins et au contact (SSAO), ombres colorées à travers le verre teinté.
- 🍃 La **lumière traverse les feuilles** et l'herbe à contre-jour.
- 🔦 **Lumières** : torches, feux de camp, lanternes, lave, magma, torches de redstone et d'âme éclairent avec leur couleur. **La torche tenue en main éclaire autour du joueur.** Les flammes vacillent.
- 💨 **Un seul vent pour tout** (nouveau en 1.1) : il tourne doucement pendant la journée, se renforce sous la pluie et l'orage. Les arbres, l'herbe, les vagues et **la pluie qui tombe en biais** suivent le même vent.
- 🌧️ **Pluie et orage** : ciel gris foncé, gros nuages, brume, **sol mouillé et flaques** avec des ronds de pluie, **éclairs** qui illuminent le ciel et le paysage.
- 💨 **Fumée** douce et transparente, éclairée par le ciel.
- ✨ **Rayons de lumière** (à travers les arbres, le matin), brume, halo autour des lumières, œil qui s'habitue à la lumière (grotte / plein soleil).

### Ce qu'il faut
| | |
|---|---|
| **Obligatoire** | [Iris](https://modrinth.com/mod/iris) + [Sodium](https://modrinth.com/mod/sodium) |
| **Carte graphique** | RTX 4060 (profil Haute) · RTX 5070 (Ultra, ~30 FPS) · RTX 5090 (Cinéma, ~60 FPS) |
| **Minecraft** | Testé sur 26.4 (Fabric) |

### Pour un monde encore plus réaliste (facultatif)
Rien de tout ça n'est obligatoire, mais ça va très bien avec Aurore Ultra :
- 🌪️ [Aurore Weather](https://modrinth.com/mod/aurore-weather) (du même auteur) : le vent pousse les bateaux, les nageurs et les objets, **les bateaux montent sur les vagues du shader**, **animations** (zombies qui titubent, mort réaliste, sable sous les pieds…), le tonnerre arrive après l'éclair selon la distance, éclairs au loin, écume, feuilles arrachées et bruit du vent.
- 🔊 [Sound Physics Remastered](https://modrinth.com/mod/sound-physics-remastered) : les sons résonnent dans les grottes et sont étouffés derrière les murs.
- 🔊 [AmbientSounds](https://modrinth.com/mod/ambientsounds) : vrais bruits de nature (vent, oiseaux, grillons, eau).
- 👣 [Presence Footsteps](https://modrinth.com/mod/presence-footsteps) : bruits de pas réalistes.
- ✨ [Visuality](https://modrinth.com/mod/visuality) : petites particules en plus (étincelles, gouttes…).
- 🎨 Packs de ressources : [Fresh Animations](https://modrinth.com/resourcepack/fresh-animations) (animaux plus vivants), [Better Leaves](https://modrinth.com/resourcepack/better-leaves) (arbres plus touffus), [Aurore UI](https://modrinth.com/resourcepack/aurore-ui) (menus bleu nuit, du même auteur).

### Installation
1. Installez **Fabric**, **Sodium** et **Iris**.
2. Mettez le fichier `aurore-ultra-1.2.0.zip` dans le dossier `.minecraft/shaderpacks`.
3. Dans le jeu : **Options → Vidéo → Packs de shaders**, choisissez **Aurore Ultra**.
4. Trop lent ? Dans **Paramètres du shader → Qualité**, choisissez **Haute**.

---

## 🇬🇧 English

**Aurore Ultra** is the most realistic shader of the Aurore family. It is a **heavy** shader for big graphics cards: about **30 FPS on an RTX 5070** (Ultra profile, measured at 2560×1300) and **60 FPS on an RTX 5090**. For modest PCs use [Aurore Shaders](https://modrinth.com/shader/aurore-shaders) instead.

### Features
- ☀️ **Physical sky** (real atmosphere scattering: blue days, orange and pink sunrises and sunsets).
- ☁️ **Volumetric 3D clouds** moving with the wind, lit from below at sunset, casting shadows on the ground.
- 🌙 **Moon with phases**, twinkling **stars** that turn through the night, **milky way**, **northern lights**.
- 🌋 **Smooth, living lava** (new in 1.1): no more big pixels, a dark cracking crust over glowing lava that slowly flows, like the water.
- 🌊 **Real waves** (new in 1.1): the water surface really rises and falls. Calm in clear weather, bigger in rain, **big waves with foam** in thunderstorms, travelling with the wind.
- 🌊 **Huge waves far out at sea** (new in 1.2): in the rain, sea-level water rolls in long, tall waves, up to 3 blocks in thunderstorms, with foam. Water close to you stays calm.
- 🌊 **Realistic water**: waves, screen-space reflections, refraction, depth-based color, **caustics**, sun glints, underwater view with light shafts.
- 🌳 **Animated trees and grass**: trees sway, leaves shiver, grass and flowers bend with gusts (stronger in rain). Shadows move too.
- 🌑 **Soft contact-hardening shadows**, SSAO, contact shadows, colored shadows through stained glass.
- 🍃 **Light through leaves** and grass when backlit.
- 🔦 **Lights**: torches, campfires, lanterns, lava, magma, redstone and soul torches glow with their own color. **A torch held in hand lights the area around the player.** Flickering flames.
- 💨 **One wind for everything** (new in 1.1): it turns slowly during the day and gets stronger in rain and storms. Trees, grass, waves and **slanted rain** all follow it.
- 🌧️ **Rain and thunderstorms**: dark grey sky, heavy clouds, mist, **wet ground and puddles** with rain ripples, **lightning** that lights up sky and land.
- 💨 Soft, see-through **smoke**.
- ✨ **Light shafts**, haze, bloom, eye adaptation.

### Requirements
| | |
|---|---|
| **Required** | [Iris](https://modrinth.com/mod/iris) + [Sodium](https://modrinth.com/mod/sodium) |
| **GPU** | RTX 4060 (High) · RTX 5070 (Ultra, ~30 FPS) · RTX 5090 (Cinematic, ~60 FPS) |
| **Minecraft** | Tested on 26.4 (Fabric) |

### For an even more realistic world (optional)
[Aurore Weather](https://modrinth.com/mod/aurore-weather) (same author): wind pushes boats, swimmers and items, **boats ride the shader's waves**, **animations** (shambling zombies, realistic deaths, sand under your feet…), thunder arrives after the flash depending on distance, far-away lightning, sea spray, blowing leaves and wind sound. Also:
[Sound Physics Remastered](https://modrinth.com/mod/sound-physics-remastered), [AmbientSounds](https://modrinth.com/mod/ambientsounds), [Presence Footsteps](https://modrinth.com/mod/presence-footsteps), [Visuality](https://modrinth.com/mod/visuality); resource packs [Fresh Animations](https://modrinth.com/resourcepack/fresh-animations), [Better Leaves](https://modrinth.com/resourcepack/better-leaves), [Aurore UI](https://modrinth.com/resourcepack/aurore-ui).

### Install
1. Install **Fabric**, **Sodium** and **Iris**.
2. Put `aurore-ultra-1.2.0.zip` in `.minecraft/shaderpacks`.
3. In game: **Options → Video → Shader Packs**, pick **Aurore Ultra**.
4. Too slow? In **Shader Settings → Quality**, choose **High**.

## License
[MIT](LICENSE) © Faissal
