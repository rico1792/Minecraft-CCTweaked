# Minecraft-CCTweaked
Code for the CC:Tweaked computer.

## AE2 Raw Materials

`matieres.lua` displays the quantities of 18 materials in an Applied
Energistics 2 network. It requires CC:Tweaked and Advanced Peripherals, with
an ME Bridge connected to the computer and an active ME network.

Copy `matieres.lua` to the computer and run `matieres`. If a monitor is
connected, the program displays the list on it; otherwise, it uses the
computer terminal. The monitor text is enlarged for readability, and the
display refreshes every 5 seconds. Use the up and down arrow keys to scroll,
or tap the top or bottom half of the monitor to move by a page. The footer
shows the current range and available controls. Press Ctrl+T to exit. Large
numbers are abbreviated, with the exact quantity in parentheses and comma
separators. Connection or read errors are displayed in place of the
quantities, and the program retries automatically.

The program counts `raw_iron`, `raw_copper`, `raw_gold`, and `raw_<metal>` for
modded metals, regardless of namespace, as well as the vanilla items coal,
redstone, lapis lazuli, emerald, diamond, and quartz. Ingots, ore blocks, and
blocks of raw material are not counted. Items with the same name from
different mods are added together.

If your modpack uses different item IDs (for example, for antimony or
titanium), edit the `materials` list near the top of the file. Use either the
name after the colon to match all mods, or a full ID such as
`modid:item_name` to match only one mod. Multiple IDs can be listed for one
material.

Compatible with both the legacy Advanced Peripherals API
`meBridge.listItems()` and the newer `me_bridge.getItems({})` API.
