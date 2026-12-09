## SLiM 6.0 recipe 14.7: Live plotting with R using system()
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_14_7_script <- slim_script(

    slim_block(initialize(), {
        initializeMutationRate(1e-07)
        initializeMutationType("m1", 0.5, "f", asFloat(0))
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, 99999)
        initializeRecombinationRate(1e-08)
        if (fileExists("/usr/bin/Rscript")) defineConstant("RSCRIPT", "/usr/bin/Rscript") else if (fileExists("/usr/local/bin/Rscript")) defineConstant("RSCRIPT", "/usr/local/bin/Rscript") else stop("Couldn't find Rscript.")
    }),

    slim_block(1, early(), {
        sim.addSubpop("p1", 5000)
        sim.setValue("fixed", NULL)
        defineConstant("pngPath", writeTempFile("plot_", ".png", ""))
        if (exists("slimgui")) slimgui.openDocument(pngPath)
    }),

    slim_block(1, Inf, early(), {
        if (sim.cycle%%10 == 0) {
            count = sim.substitutions.size()
            sim.setValue("fixed", c(sim.getValue("fixed"), count))
        }
        if (sim.cycle%%1000 != 0) return
        y = sim.getValue("fixed")
        rstr = paste("{", "x <- (1:" + size(y) + ") * 10", "y <- c(" + paste(y, sep = ", ") + ")", "png(width=4, height=4, units=\"in\", res=72, file=\"" + pngPath + "\")", "par(mar=c(4.0, 4.0, 1.5, 1.5))", "plot(x=x, y=y, xlim=c(0, 50000), ylim=c(0, 500), type=\"l\",", "xlab=\"Generation\", ylab=\"Fixed mutations\", cex.axis=0.95,", "cex.lab=1.2, mgp=c(2.5, 0.7, 0), col=\"red\", lwd=2,", "xaxp=c(0, 50000, 2))", "box()", "dev.off()", "}", sep = "\n")
        scriptPath = writeTempFile("plot_", ".R", rstr)
        system(RSCRIPT, args = scriptPath)
        deleteFile(scriptPath)
    }),

    slim_block(50000, late(), {
        sim.outputFixedMutations()
    })
)

attr(recipe_14_7_script, "original_slim") <- slimr::slim_get_recipe("14.7")
