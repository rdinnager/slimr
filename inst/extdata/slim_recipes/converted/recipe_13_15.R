## SLiM 6.0 recipe 13.15: Accumulation of mutational effects in a Continuum-of-Alleles model
## Generated from the original recipe by as_slimr_script() in data-raw/slim_recipes.R.
## Do not edit by hand.

recipe_13_15_script <- slim_script(

    slim_block(initialize(), {
        defineConstant("M_RATE", 0.01)
        defineConstant("M_VAR", 0.01)
        defineConstant("M_SD", sqrt(M_VAR))
        defineConstant("S_VAR", asFloat(100))
        defineConstant("S_SD", sqrt(S_VAR))
        defineConstant("E_VAR", asFloat(1))
        defineConstant("E_SD", sqrt(E_VAR))
        defineConstant("N", 2000)
        defineConstant("N_LOCI", 16)
        defineConstant("VA_EXP", expectedVA(N_LOCI, S_VAR, E_VAR, M_RATE, M_VAR, N))
        initializeSex()
        t = initializeTrait("trait1", "additive", individualOffsetSD = E_SD)
        t.mutationEffectPalette = Palette(c(-4, 4), c("red", "yellow", "green3"))
        initializeChromosome(1, type = "A")
        initializeMutationType("m1", NAN, "n", asFloat(0), M_SD)
        m1.mutationStackPolicy = "a"
        m1.setDefaultHemizygousDominanceForTrait(NULL, 0.5)
        initializeGenomicElementType("g1", m1, asFloat(1))
        initializeGenomicElement(g1, 0, N_LOCI - 1)
        initializeMutationRate(M_RATE)
        initializeRecombinationRate(0.5)
    }),

    slim_block(1, late(), {
        sim.addSubpop("p1", N)
        defineConstant("LOG", community.createLogFile("./log.csv"))
        LOG.addTick()
        LOG.addCustomColumn("VA", "calcVA();")
        LOG.addCustomColumn("VD", "calcVD();")
        LOG.addCustomColumn("VG", "calcVG();")
        LOG.addCustomColumn("VP", "calcVP();")
    }),

    slim_block(1, 5000, late(), {
        sim.demandPhenotype(NULL, NULL)
        phenotypes = p1.individuals.trait1
        p1.individuals.fitnessScaling = dnorm(phenotypes, asFloat(0), S_SD)
    }),

    slim_block(seq(from = 10, to = 5000, by = 10), late(), {
        LOG.logRow()
        plot = slimgui.createPlot("Evolution of variance under CoA", xrange = c(0, 5000), yrange = c(asFloat(0), asFloat(2) * VA_EXP), xlab = "tick", ylab = "variance", width = 800, height = 300)
        plot.abline(h = VA_EXP, color = "darkgray", lwd = asFloat(2))
        ticks = slimgui.logFileData(LOG, "tick")
        logVA = slimgui.logFileData(LOG, "VA")
        logVD = slimgui.logFileData(LOG, "VD")
        logVG = slimgui.logFileData(LOG, "VG")
        logVP = slimgui.logFileData(LOG, "VP")
        logVE = logVP - logVG
        plot.points(x = ticks, y = logVA, symbol = 16, color = "red", size = 0.6)
        plot.points(x = ticks, y = logVD, symbol = 16, color = "gold1", size = 0.3)
        plot.points(x = ticks, y = logVG, symbol = 16, color = "black", size = 0.3)
        plot.points(x = ticks, y = logVP, symbol = 16, color = "cornflowerblue", size = 0.3)
        plot.points(x = ticks, y = logVE, symbol = 16, color = "chartreuse3", size = 0.3)
        plot.addLegend("topLeft")
        plot.legendLineEntry("VA (expected)", color = "darkgray", lwd = asFloat(2))
        plot.legendPointEntry("VA", symbol = 16, color = "red", size = 0.6)
        plot.legendPointEntry("VD", symbol = 16, color = "gold1", size = 0.3)
        plot.legendPointEntry("VG", symbol = 16, color = "black", size = 0.3)
        plot.legendPointEntry("VP", symbol = 16, color = "cornflowerblue", size = 0.3)
        plot.legendPointEntry("VE", symbol = 16, color = "chartreuse3", size = 0.3)
    }),

    slim_function("i$ loci", "f$ s_var", "f$ e_var", "f$ m_rate", "f$ m_var", "i$ n", name = "expectedVA", return_type = "float", body = {
        se_var = s_var + e_var
        return(loci * (sqrt(se_var^2/(4 * n^2) + 4 * m_rate * m_var * se_var) - se_var/(2 * n)))
    })
)

attr(recipe_13_15_script, "original_slim") <- slimr::slim_get_recipe("13.15")
