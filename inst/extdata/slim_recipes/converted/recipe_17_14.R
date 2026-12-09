## SLiM 6.0 recipe 17.14: Directed dispersal with the SpatialMap class
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_17_14_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("K", 1000)
        initializeSLiMModelType("nonWF")
        initializeSLiMOptions(dimensionality = "xy", periodicity = "xy")
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", K)
        p1.individuals.setSpatialPosition(c(asFloat(0), asFloat(0)))
        p1.individuals.color = rainbow(K)
        do
        {
            m = matrix(rbinom(16, 1, 0.2), ncol = 4, byrow = T)
            m = cbind(m, m[, 0])
            m = rbind(m, m[0, ])
        }
        while ((sum(m) == 0) | (sum(m) == 1)) slimr_special__
        map = p1.defineSpatialMap("habitat", "xy", m, valueRange = c(0, 1), colors = c("black", "white"))
        defineConstant("MAP", map)
    }),

    slim_block(2, late(), {
        MAP.interpolate(15, method = "cubic")
    }),

    slim_block(3, late(), {
        MAP.rescale()
    }),

    slim_block(4, late(), {
        MAP.smooth(0.3, "n", 0.1)
    }),

    slim_block(5, late(), {
        MAP.rescale()
    }),

    slim_block(6, late(), {
        MAP.interpolate = T
    }),

    slim_block(10, late(), {
        p1.individuals.setSpatialPosition(p1.pointUniform(K))
    }),

    slim_block(11, 100000, late(), {
        inds = p1.individuals
        pos = inds.spatialPosition
        pos = MAP.sampleNearbyPoint(pos, INF, "n", 0.002)
        inds.setSpatialPosition(pos)
    })
)

attr(recipe_17_14_script, "original_slim") <- slimr::slim_get_recipe("17.14")
