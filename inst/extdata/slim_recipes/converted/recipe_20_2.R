## SLiM 6.0 recipe 20.2: A two-species model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_20_2_script <- slim_script(

    slim_block(fox = initialize(), {
        initializeSpecies(tickModulo = 3, tickPhase = 5, avatar = "🦊")
    }),

    slim_block(mouse = initialize(), {
        initializeSpecies(tickModulo = 1, tickPhase = 1, avatar = "🐭")
    }),

    slim_block(1, early(), {
        fox.addSubpop("p1", 50)
        mouse.addSubpop("p2", 500)
    }),

    slim_block(2000, late(), {
        fox.outputFixedMutations()
        mouse.outputFixedMutations()
    })
)

attr(recipe_20_2_script, "original_slim") <- slimr::slim_get_recipe("20.2")
