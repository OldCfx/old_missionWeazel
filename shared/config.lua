Config = {}

Config.Reward = 2500  -- récompense

Config.Cooldown = 300 -- cooldown

Config.StartNPC = {   -- pnj start mission
    model = 'a_m_y_business_01',
    coords = vec4(-554.835144, -916.602173, 22.871094, 269.291351)
}

Config.Targets = { -- pnj a prendre en photo
    {
        model = 'a_f_y_hipster_01',
        coords = vector4(-779.617554, -914.624146, 17.967773, 167.244080),
        animDict = 'switch@trevor@jerking_off',
        animName = 'trev_jerking_off_loop'
    },
    {
        model = 'a_f_m_fatbla_01',
        coords = vector4(-805.621948, -959.393433, 17.192627, 249.448822),
        animDict = 'amb@world_human_smoking@female@idle_a',
        animName = 'idle_b'
    }

}


Config.Blips = { -- blips start
    {
        name = "Mission weazel",
        sprite = 184,
        color = 4,
        scale = 0.8,
        coords = vec4(-554.835144, -916.602173, 22.871094, 269.291351)
    }
}
