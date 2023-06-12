COLLISION_GROUPS = {
    arrow = 1,
    enemies = 2,
    tower = 3,
    ground = 4,
    ladder = 5,
    aeon_shield = 6,
    warlock_barrier = 7,
    enemies_inv = 8,
    trap = 9,
    projectiles = 10,
    buttons = 11,
    destroyable_projectiles = 12,
}

BUTTON_CLASS = "ButtonShield"
LADDER_CLASS = "Ladder"
TOWER_CLASS = "Tower"
AEON_CLASS = "Aeon"
PROJECTILE_CLASS = "Projectile"
GROUND_CLASS = "Ground"
BOMB_BODY = "BombBody"
ARROW_CLASS = "Arrow"

HERO_PROJECTILE_TAG = 1
ENEMY_TAG = 2
ENEMY_BODY_DMG_TAG = 3
ENEMY_PROJECTILE_TAG = 4
LADDER_TAG = 5
TOWER_TAG = 6
ARROW_BARRIER_TAG = 7
ENEMY_DESTROYABLE_PROJECTILE_TAG = 8
HERO_SPECIAL_PROJECTILE_TAG = 10

STATE_GAME = "game"
STATE_MENU = "menu"
STATE_END = "end"
STATE_UPGRADE_MENU = "upgrade_menu"
COOLDOWN_MODIFIER = 0
NEW_GAME = 1
SCORES = 2
HOW_TO = 3
CREDITS = 4
ENEMIES_POOL = {
    fly = {},
    buzzin = {},
    hopper = {},
    metalhead = {},
    necro = {},
    phantom = {},
    warlock = {},
    dreadlord = {},
    hellminer = {} 
}
GAME_OBJECT = nil
DIFFICULTY_EZ_PATTERNS = {"line", "arc", "line", "line", "line"}
DIFFICULTY_MED_PATTERNS = {"line", "arc", "line", "arc", "line"} 
DIFFICULTY_HARD_PATTERNS = {"line", "arc", "arc", "line", "arc"}
