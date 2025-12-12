Config = {}

-- الكوماند
Config.Command = 'giveitemui'

-- أقل صلاحية للكوماند
Config.MinPermission = 'admin'

-- الصلاحيات اللي يقدرون يستخدمون السكربت
Config.AllowedPermissions = {
    'admin',
    'god',
}

-- أسماء الموارد المرتبطة
Config.CoreResource  = 'qb-core'
Config.OxLibResource = 'ox_lib'

-- عنوان المينيو
Config.MenuTitle = 'Give Item Menu'

-- إعدادات اللوق
Config.EnableConsoleLog = true      -- لوق في الكونسول
Config.EnableDiscordLog = true      -- لوق في الديسكورد
Config.Webhook = ''                 -- حط ويب هوك هنا لو تبي لوق ديسكورد، خله فاضي لو ما تبي
