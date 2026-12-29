extends EnemySpawner
## La Madre de los Ecos aparece recién cuando la misión te manda contra ella.


static func called(step: QuestStep) -> bool:
	return step != null and step.target == &"madre_ecos"


func wanted() -> bool:
	return super() and called(QuestService.current_step(&"m7_ecos"))
