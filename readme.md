# 📸 old_missionWeazel

Offer a new legal activity to your players: become a freelance photographer for Weazel News! 📰

![Preview](preview.gif)

## ✨ Features

* 🎨 **Modern UI:** A clean interface displaying the assigned target and mission directives.
* 🎯 **Dynamic Targets:** Randomly generated NPCs that spawn only during the mission, featuring custom idle animations.
* 📸 **Realistic Photography:** Native camera animation with flash effects. The player must remain perfectly still for 5 seconds to focus; moving will result in a blurry photo and require a retry.
* 🛡️ **Security & Cooldown:** Strict server-side checks for rewards and distances to prevent exploitation, alongside a configurable cooldown timer to prevent farming.
* 💻 **Discord Logs:** Integrated webhooks to track player activities and completed contracts.
* ⚙️ **Highly Configurable:** Easily add your own targets, adjust payout amounts, and modify coordinates via the configuration file.

## ⚙️ Dependencies

* **ESX Framework**

## 📥 Installation

1. Download the repository and extract the files.
2. Rename the folder to `old_missionWeazel`.
3. Place the folder into your server's `resources` directory.
4. Add `ensure old_missionWeazel` to your `server.cfg` file.
5. Adjust the settings in the `shared/config.lua` file to fit your server's economy and map layout.
6. Add your webhook in the `server/main.lua` file.