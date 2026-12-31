<p align="center">
  <img src="icon.png" width="160" alt="Zim Totem Guard">
</p>

<h1 align="center">Zim Totem Guard</h1>

<p align="center">
  Клиентский Fabric-мод для 1.21.11. Защищает тотем от случайного клика в инвентаре<br>
  и не даёт положить Glowstone Dust в слоты.
</p>

<p align="center">
  <img src="https://img.shields.io/github/v/release/Zimberkik/ZimTotemGuard?style=flat-square" alt="Release">
  <img src="https://img.shields.io/badge/Minecraft-1.21.11-brightgreen?style=flat-square" alt="Minecraft">
  <img src="https://img.shields.io/badge/Fabric-0.18.4%2B-blue?style=flat-square" alt="Fabric">
  <img src="https://img.shields.io/badge/Java-21-orange?style=flat-square" alt="Java">
</p>

## Установка

1. Скачай `ZimTotemGuard-1.0.0.jar` из [последнего релиза](https://github.com/Zimberkik/ZimTotemGuard/releases/latest).
2. Положи его в папку `mods` своего Fabric-профиля 1.21.11.
3. Запусти игру. Fabric API не требуется, мод полностью клиентский — на сервере ничего ставить не нужно.

## Что делает

**Тотем бессмертия**
- Тотем, лежащий в левой руке или 9-м слоте хотбара, нельзя уронить в **пустой** слот инвентаря — клик просто игнорируется.
- В **занятый** слот свап разрешён (тотем меняется местами с предметом).
- Положить тотем в руку / 9-й слот можно всегда.
- Тотем, взятый на курсор именно из руки / 9-го слота, тоже не кладётся в пустую ячейку инвентаря (только в руку, 9-й слот, занятую ячейку или выброс).
- Тотемы в остальных ячейках двигаются свободно: клик, свап, shift-клик — ничего не блокируется.

**Glowstone Dust**
- Не кладётся ни в один слот инвентаря, ни в руку, ни в хотбар — любые попытки блокируются.
- Выкинуть можно: взять на курсор и нажать Q (или клик мимо окна).

## Сборка из исходников

```powershell
# нужен JDK 21
$env:JAVA_HOME = "путь\к\jdk-21"
.\gradlew.bat build --no-daemon
```

Готовый jar появится в `build/libs/ZimTotemGuard-1.0.0.jar`.

## Гайд для ИИ

### Стек
- Fabric Loom **1.14-SNAPSHOT** (резолвится в 1.14.10), Gradle **9.2.1**, Java **21**, Yarn **1.21.11+build.4**, Loader 0.18.4.
- Fabric API не используется.

### Структура
```
src/main/java/com/zimsoft/zimtotemguard/
  ZimTotemGuard.java                 # ClientModInitializer, только лог
  Guard.java                         # вся логика правил
  mixin/MixinClientPlayerInteractionManager.java
src/main/resources/
  fabric.mod.json                    # id zimtotemguard, environment client
  zimtotemguard.mixins.json          # client: [MixinClientPlayerInteractionManager]
  assets/zimtotemguard/icon.png      # 128x128, рисуется tools/make_icon.ps1
tools/make_icon.ps1                  # GDI+, 512 -> 128, без кириллицы в коде
```

### Точка перехвата
`net.minecraft.client.network.ClientPlayerInteractionManager#clickSlot(int syncId, int slotId, int button, SlotActionType actionType, PlayerEntity player)` — intermediary `method_2906`, дескриптор `(IIILdhu;Lddm;)V`. Инжект в `HEAD`, `cancellable`.

Это единственный клиентский путь для всех кликов по слотам: обычный клик, shift-клик, свап хотбара цифрами, свап левой руки (button = 40), drag. Отмена здесь не отправляет `ClickSlotC2SPacket` и не трогает локальный курсор — рассинхрона нет.

### Логика (Guard.shouldBlock)
- `THROW` / `CLONE` — всегда разрешены (выброс Q, креатив).
- `slotIndex < 0` (клик мимо окна) — разрешён.
- Зоны слота через `slot.inventory instanceof PlayerInventory` + `slot.getIndex()`:
  - `0..7` и `9..35` → обычный слот (`ZONE_NORMAL`)
  - `8` → 9-й слот хотбара (`ZONE_NINTH`)
  - `40` → левая рука (`ZONE_OFFHAND`)
- `PICKUP` / `PICKUP_ALL` / `QUICK_CRAFT`: блок, если на курсоре glowstone; блок, если на курсоре тотем и целевой слот пустой и это `ZONE_NORMAL`.
- `SWAP`: источник ищется по `button` (0..8 — хотбар, 40 — рука). Блок, если glowstone в источнике или в цели; блок, если тотем в источнике, цель пустая и `ZONE_NORMAL`.
- `QUICK_MOVE`: блок для glowstone в слоте; блок для тотема в `ZONE_NINTH`/`ZONE_OFFHAND` (shift-клик утащил бы его в инвентарь).

### Грабли
- Индексы `PlayerInventory`: 0..8 хотбар, 9..35 основной, 36..39 броня, 40 offhand. Не путать с индексами слотов `PlayerScreenHandler` (там 9..35 основной, 36..44 хотбар, 45 рука) — поэтому зоны считаются по `slot.getIndex()`, а не по индексу слота в хендлере: работает и в сундуках.
- Миксин рефмапится Loom'ом: в собранном jar имя метода уже `method_2906`, это нормально.
- `.ps1` с иконкой держать в ASCII (кириллица в PS 5.1 ломает парсинг без BOM).
- Иконку не генерировать ИИ-картинками — только код (`tools/make_icon.ps1`).
