COLLISION_GROUPS = {
    arrow = 1,
    enemies = 2,
    tower = 3,
    ground = 4,
    ladder = 5,
    aeon_barrier = 6,
    warlock_barrier = 7,
    enemies_inv = 8,
    trap = 9,
    projectiles = 10
}

ARROW_CLASS = "Arrow"
LADDER_CLASS = "Ladder"
TOWER_CLASS = "Tower"
AEON_CLASS = "Aeon"
PROJECTILE_CLASS = "Projectile"
GROUND_CLASS = "Ground"
BOMB_BODY = "BombBody"

STATE_GAME = "game"
STATE_MENU = "menu"
STATE_END = "end"
STATE_UPGRADE_MENU = "upgrade_menu"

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
GAME_CLASS = nil
DIFFICULTY_EZ_PATTERNS = {"line", "arc", "line", "line", "line"}
DIFFICULTY_MED_PATTERNS = {"line", "arc", "line", "arc", "line"} 
DIFFICULTY_HARD_PATTERNS = {"line", "arc", "arc", "line", "arc"}
