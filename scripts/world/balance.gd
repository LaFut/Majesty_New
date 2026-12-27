extends Resource
## Вероятности указаны в процентах за хозяйственный ход.
@export_group("Налёты и торговля")
@export_range(0,100) var raid_chance := 22
@export_range(0,100) var guarded_raid_chance := 4
@export_range(0,100) var interception_chance := 45
@export_range(1,4) var raid_cooldown := 4
@export_group("Логова")
@export_range(0,100) var hunt_chance := 55
@export_range(0,100) var bandit_hunt_chance := 25
@export_range(1,50) var fortification_cost := 6
@export_range(0,3) var training_limit := 3
@export_group("Поселения")
@export_range(1,12) var construction_cost := 3
@export_range(1,12) var drill_cost := 3
@export_range(0,10) var militia_health := 3
@export_range(0,10) var militia_damage := 1
