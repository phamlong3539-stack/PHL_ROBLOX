--[[
=======================================================================
  TEDDY HUB PRO  ·  PHAM LONG EDITION
  Giao diện chuyên nghiệp · Việt hóa toàn bộ · Tối ưu hiệu năng
  Dành cho Teddy Hub (Blox Fruits)
  ---------------------------------------------------------------------
  CÁCH DÙNG (1 dòng duy nhất):
     loadstring(game:HttpGet("https://raw.githubusercontent.com/<tai-khoan-cua-ban>/<repo>/main/TeddyHubPro.lua"))()

  Script tự tải Teddy Hub gốc rồi làm mới toàn bộ menu:
     - Giao diện tối hiện đại (xanh ngọc – tím), chữ rõ, nút dễ bấm
     - Việt hóa toàn bộ tên mục và nút (kể cả chữ thay đổi liên tục)
     - Chế độ nhẹ: bỏ gradient + blur để đỡ lag, đỡ nóng máy
     - Nút nổi: tìm kiếm nhanh tính năng, ẩn/hiện menu, bật chế độ nhẹ

  Muốn đổi link hub gốc: sửa CONFIG.HUB_LOADER bên dưới.
=======================================================================
]]

-- =====================================================================
--  1. CẤU HÌNH
-- =====================================================================
local CONFIG = {
    HUB_LOADER    = "https://robloxscriptbest.com/script/loader.php?script=teddyhub",
    AUTO_LOAD_HUB = true,   -- true = tự tải hub gốc | false = bạn tự chạy hub trước
    LANGUAGE      = "vi",   -- "vi" = tiếng Việt | "en" = giữ tiếng Anh
    BRAND         = "TEDDY HUB PRO",
    BRAND_SUB     = "PHẠM LONG EDITION",
    MIN_TEXT      = 12,     -- cỡ chữ nhỏ nhất sau khi làm mới
    MAX_TEXT      = 20,     -- cỡ chữ lớn nhất
    TEXT_SCALE    = 1.14,   -- hệ số phóng chữ
    LIGHT_MODE    = true,   -- chế độ nhẹ (bỏ gradient, tắt blur)
    SHOW_FPS      = true,
}

-- =====================================================================
--  2. DỊCH VỤ & MÔI TRƯỜNG
-- =====================================================================
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local Lighting          = game:GetService("Lighting")
local LocalPlayer       = Players.LocalPlayer
local ENV               = (getgenv and getgenv()) or _G

-- Chạy lại script nhiều lần vẫn gọn: gỡ bản cũ trước.
if type(ENV.TeddyHubProCleanup) == "function" then
    pcall(ENV.TeddyHubProCleanup)
end

local playerGui = LocalPlayer:WaitForChild("PlayerGui")

-- =====================================================================
--  3. BẢNG MÀU & BIẾN TRẠNG THÁI
-- =====================================================================
local C = {
    bg       = Color3.fromRGB(8, 11, 20),
    surface  = Color3.fromRGB(15, 21, 38),
    surface2 = Color3.fromRGB(22, 30, 54),
    card     = Color3.fromRGB(28, 38, 68),
    line     = Color3.fromRGB(52, 68, 112),
    accent   = Color3.fromRGB(56, 222, 236),
    accent2  = Color3.fromRGB(156, 124, 255),
    text     = Color3.fromRGB(233, 240, 255),
    muted    = Color3.fromRGB(148, 166, 206),
    ok       = Color3.fromRGB(60, 224, 150),
    warn     = Color3.fromRGB(255, 198, 92),
    danger   = Color3.fromRGB(255, 104, 128),
}

local lightMode = CONFIG.LIGHT_MODE
local created, restores, conns = {}, {}, {}
local styled  = setmetatable({}, { __mode = "k" })
local applied = setmetatable({}, { __mode = "k" })
local tracked = {}
local trackedCount = 0
local ourGui, hubRoot
local strokeBudget = 260

-- =====================================================================
--  4. TIỆN ÍCH
-- =====================================================================
local function keep(inst)
    created[#created + 1] = inst
    return inst
end

local function addConn(c)
    conns[#conns + 1] = c
    return c
end

local function setProp(o, prop, value, record)
    local ok, cur = pcall(function() return o[prop] end)
    if not ok or cur == value then return end
    if record then
        restores[#restores + 1] = { obj = o, prop = prop, val = cur }
    end
    pcall(function() o[prop] = value end)
end

local function trimText(s)
    s = tostring(s or "")
    s = s:gsub("^%s+", ""):gsub("%s+$", "")
    s = s:gsub("^[%p%s]+", ""):gsub("[%p%s]+$", "")
    return s
end

local ACCENTS = {
    {"à", "a"},    {"À", "a"},    {"á", "a"},    {"Á", "a"},    {"ả", "a"},    {"Ả", "a"},
    {"ã", "a"},    {"Ã", "a"},    {"ạ", "a"},    {"Ạ", "a"},    {"ă", "a"},    {"Ă", "a"},
    {"ằ", "a"},    {"Ằ", "a"},    {"ắ", "a"},    {"Ắ", "a"},    {"ẳ", "a"},    {"Ẳ", "a"},
    {"ẵ", "a"},    {"Ẵ", "a"},    {"ặ", "a"},    {"Ặ", "a"},    {"â", "a"},    {"Â", "a"},
    {"ầ", "a"},    {"Ầ", "a"},    {"ấ", "a"},    {"Ấ", "a"},    {"ẩ", "a"},    {"Ẩ", "a"},
    {"ẫ", "a"},    {"Ẫ", "a"},    {"ậ", "a"},    {"Ậ", "a"},    {"è", "e"},    {"È", "e"},
    {"é", "e"},    {"É", "e"},    {"ẻ", "e"},    {"Ẻ", "e"},    {"ẽ", "e"},    {"Ẽ", "e"},
    {"ẹ", "e"},    {"Ẹ", "e"},    {"ê", "e"},    {"Ê", "e"},    {"ề", "e"},    {"Ề", "e"},
    {"ế", "e"},    {"Ế", "e"},    {"ể", "e"},    {"Ể", "e"},    {"ễ", "e"},    {"Ễ", "e"},
    {"ệ", "e"},    {"Ệ", "e"},    {"ì", "i"},    {"Ì", "i"},    {"í", "i"},    {"Í", "i"},
    {"ỉ", "i"},    {"Ỉ", "i"},    {"ĩ", "i"},    {"Ĩ", "i"},    {"ị", "i"},    {"Ị", "i"},
    {"ò", "o"},    {"Ò", "o"},    {"ó", "o"},    {"Ó", "o"},    {"ỏ", "o"},    {"Ỏ", "o"},
    {"õ", "o"},    {"Õ", "o"},    {"ọ", "o"},    {"Ọ", "o"},    {"ô", "o"},    {"Ô", "o"},
    {"ồ", "o"},    {"Ồ", "o"},    {"ố", "o"},    {"Ố", "o"},    {"ổ", "o"},    {"Ổ", "o"},
    {"ỗ", "o"},    {"Ỗ", "o"},    {"ộ", "o"},    {"Ộ", "o"},    {"ơ", "o"},    {"Ơ", "o"},
    {"ờ", "o"},    {"Ờ", "o"},    {"ớ", "o"},    {"Ớ", "o"},    {"ở", "o"},    {"Ở", "o"},
    {"ỡ", "o"},    {"Ỡ", "o"},    {"ợ", "o"},    {"Ợ", "o"},    {"ù", "u"},    {"Ù", "u"},
    {"ú", "u"},    {"Ú", "u"},    {"ủ", "u"},    {"Ủ", "u"},    {"ũ", "u"},    {"Ũ", "u"},
    {"ụ", "u"},    {"Ụ", "u"},    {"ư", "u"},    {"Ư", "u"},    {"ừ", "u"},    {"Ừ", "u"},
    {"ứ", "u"},    {"Ứ", "u"},    {"ử", "u"},    {"Ử", "u"},    {"ữ", "u"},    {"Ữ", "u"},
    {"ự", "u"},    {"Ự", "u"},    {"ỳ", "y"},    {"Ỳ", "y"},    {"ý", "y"},    {"Ý", "y"},
    {"ỷ", "y"},    {"Ỷ", "y"},    {"ỹ", "y"},    {"Ỹ", "y"},    {"ỵ", "y"},    {"Ỵ", "y"},
    {"đ", "d"},    {"Đ", "d"},
}

local VLOWER = {
    {"À", "à"},    {"Á", "á"},    {"Ả", "ả"},    {"Ã", "ã"},    {"Ạ", "ạ"},    {"Ă", "ă"},
    {"Ằ", "ằ"},    {"Ắ", "ắ"},    {"Ẳ", "ẳ"},    {"Ẵ", "ẵ"},    {"Ặ", "ặ"},    {"Â", "â"},
    {"Ầ", "ầ"},    {"Ấ", "ấ"},    {"Ẩ", "ẩ"},    {"Ẫ", "ẫ"},    {"Ậ", "ậ"},    {"È", "è"},
    {"É", "é"},    {"Ẻ", "ẻ"},    {"Ẽ", "ẽ"},    {"Ẹ", "ẹ"},    {"Ê", "ê"},    {"Ề", "ề"},
    {"Ế", "ế"},    {"Ể", "ể"},    {"Ễ", "ễ"},    {"Ệ", "ệ"},    {"Ì", "ì"},    {"Í", "í"},
    {"Ỉ", "ỉ"},    {"Ĩ", "ĩ"},    {"Ị", "ị"},    {"Ò", "ò"},    {"Ó", "ó"},    {"Ỏ", "ỏ"},
    {"Õ", "õ"},    {"Ọ", "ọ"},    {"Ô", "ô"},    {"Ồ", "ồ"},    {"Ố", "ố"},    {"Ổ", "ổ"},
    {"Ỗ", "ỗ"},    {"Ộ", "ộ"},    {"Ơ", "ơ"},    {"Ờ", "ờ"},    {"Ớ", "ớ"},    {"Ở", "ở"},
    {"Ỡ", "ỡ"},    {"Ợ", "ợ"},    {"Ù", "ù"},    {"Ú", "ú"},    {"Ủ", "ủ"},    {"Ũ", "ũ"},
    {"Ụ", "ụ"},    {"Ư", "ư"},    {"Ừ", "ừ"},    {"Ứ", "ứ"},    {"Ử", "ử"},    {"Ữ", "ữ"},
    {"Ự", "ự"},    {"Ỳ", "ỳ"},    {"Ý", "ý"},    {"Ỷ", "ỷ"},    {"Ỹ", "ỹ"},    {"Ỵ", "ỵ"},
    {"Đ", "đ"},
}

local function stripAccents(s)
    s = tostring(s or "")
    for i = 1, #ACCENTS do
        local p = ACCENTS[i]
        if s:find(p[1], 1, true) then
            s = s:gsub(p[1], p[2])
        end
    end
    return s
end

local function vlower(s)
    s = tostring(s or "")
    for i = 1, #VLOWER do
        local p = VLOWER[i]
        if s:find(p[1], 1, true) then
            s = s:gsub(p[1], p[2])
        end
    end
    return s:lower()
end

local normCache = {}
local function normSearch(s)
    s = tostring(s or "")
    local hit = normCache[s]
    if hit then return hit end
    local out = s:gsub("<[^>]->", "")
    out = stripAccents(out):lower()
    out = out:gsub("[^%w%s_%-]+", " ")
    out = out:gsub("%s+", " ")
    out = out:match("^%s*(.-)%s*$") or ""
    if #normCache > 8000 then normCache = {} end
    normCache[s] = out
    return out
end

-- =====================================================================
--  5. TỪ ĐIỂN VIỆT HÓA
-- =====================================================================
local DICT = {
    ["above"] = "Phía trên",    ["accept allies"] = "Chấp nhận đồng minh",    ["accept quests"] = "Nhận nhiệm vụ",
    ["accessories"] = "Phụ kiện",    ["active quest"] = "Nhiệm vụ đang làm",    ["active: idle"] = "Hoạt động: Đang chờ",
    ["advance fruit stock"] = "Kho trái nâng cao",    ["advanced fruit dealer"] = "Đại lý trái cao cấp",    ["aimbot"] = "Tự ngắm",
    ["aimbot camera closet players"] = "Tự ngắm người gần camera",    ["aimbot method skills"] = "Tự ngắm kỹ năng",    ["aimbot status"] = "Trạng thái tự ngắm",
    ["all players on server"] = "Tất cả người chơi trong máy chủ",    ["anti afk"] = "Chống AFK",    ["apply"] = "Áp dụng",
    ["auto awaken"] = "Tự thức tỉnh",    ["auto awakening"] = "Tự động thức tỉnh",    ["auto break gifts & kill christmas mobs"] = "Phá quà và diệt quái",
    ["auto buy"] = "Tự mua",    ["auto buy bait"] = "Tự động mua mồi",    ["auto buy chip"] = "Tự mua chip",
    ["auto buy fruit"] = "Tự mua trái",    ["auto christmas"] = "Tự động Giáng sinh",    ["auto click"] = "Tự đánh",
    ["auto collect"] = "Tự nhặt",    ["auto collect fruit"] = "Tự động nhặt trái",    ["auto collect fruit spawn"] = "Tự nhặt trái mới xuất hiện",
    ["auto complete trial race"] = "Tự động hoàn thành thử thách tộc",    ["auto deliver gifts via chimney"] = "Giao quà qua ống khói",    ["auto eat best fruit"] = "Tự ăn trái tốt nhất",
    ["auto farm"] = "Tự động cày",    ["auto farm bone"] = "Tự farm xương",    ["auto farm bones"] = "Tự farm xương",
    ["auto farm boss"] = "Tự động cày boss",    ["auto farm bosses"] = "Tự săn boss",    ["auto farm cake prince"] = "Tự săn Cake Prince",
    ["auto farm chest"] = "Tự động cày rương",    ["auto farm chests"] = "Tự nhặt rương",    ["auto farm level"] = "Tự động cày cấp",
    ["auto farm mastery"] = "Tự cày thông thạo",    ["auto farm material"] = "Tự động cày nguyên liệu",    ["auto farm materials"] = "Tự kiếm nguyên liệu",
    ["auto farm nearest"] = "Tự động cày quái gần nhất",    ["auto farm nearest mob"] = "Tự đánh quái gần nhất",    ["auto farm nearest mobs"] = "Tự đánh quái gần nhất",
    ["auto farm off"] = "Tự cày · Tắt",    ["auto farm on"] = "Tự cày · Bật",    ["auto farm tyrant of the skies"] = "Tự săn Tyrant of the Skies",
    ["auto find fruit"] = "Tự tìm trái",    ["auto fishing"] = "Tự động câu cá",    ["auto haki"] = "Tự bật Haki",
    ["auto hop"] = "Tự đổi máy chủ",    ["auto mastery farm"] = "Tự động cày thông thạo",    ["auto next island"] = "Tự sang đảo tiếp theo",
    ["auto pull lever"] = "Tự động kéo cần gạt",    ["auto quest"] = "Tự nhận nhiệm vụ",    ["auto raid"] = "Tự đột kích",
    ["auto random fruit"] = "Tự động quay trái",    ["auto sell"] = "Tự bán",    ["auto sell fish"] = "Tự động bán cá",
    ["auto set spawn point"] = "Tự động đặt điểm hồi sinh",    ["auto snipe mirage dealer"] = "Tự canh mua ở đảo Mirage",    ["auto start raid"] = "Tự động bắt đầu Raid",
    ["auto store fruit"] = "Tự động cất trái",    ["auto summon & kill krampus"] = "Triệu hồi và diệt Krampus",    ["auto train v4"] = "Tự động luyện V4",
    ["automated level, material, boss & chest farming"] = "Tự cày cấp, kiếm nguyên liệu, săn boss và nhặt rương",    ["automated level, material, boss and chest farming"] = "Tự cày cấp, kiếm nguyên liệu, săn boss và nhặt rương",    ["automatic"] = "Tự động",
    ["automation"] = "Tự động",    ["awaken"] = "Thức tỉnh",    ["awakening"] = "Thức tỉnh",
    ["b l o x f r u i t s"] = "B L O X F R U I T S",    ["back"] = "Quay lại",    ["bait"] = "Mồi câu",
    ["behind"] = "Phía sau",    ["below"] = "Phía dưới",    ["berries"] = "Quả mọng",
    ["best stats"] = "CHỈ SỐ CAO NHẤT",    ["blox fruit"] = "TRÁI ÁC QUỶ",    ["blox fruit dealer"] = "Đại lý trái ác quỷ",
    ["blox fruit gacha"] = "Gacha trái ác quỷ",    ["blox fruit · v2"] = "BLOX FRUIT · V2",    ["blox fruits"] = "Blox Fruits",
    ["boost fps"] = "Tăng FPS",    ["boss"] = "Boss",    ["boss farming"] = "Săn boss",
    ["bosses"] = "Boss",    ["bosses nearby"] = "Boss gần đây",    ["bring"] = "Gom",
    ["bring enemies"] = "Gom quái",    ["bring fruit"] = "Gom trái",    ["bring mob"] = "Gom quái",
    ["bring mobs"] = "Gom quái",    ["bring radius"] = "Bán kính gom quái",    ["buddha"] = "Phật tổ",
    ["buy"] = "Mua",    ["buy chip"] = "Mua chip",    ["buys picked fruits from the advanced fruit"] = "Mua trái đã chọn ở đại lý cao cấp",
    ["buys picked fruits from the advanced fruit dealer"] = "Mua trái đã chọn ở đại lý cao cấp",    ["buys picked fruits from the advanced fruit dealer on mirage island"] = "Mua trái đã chọn ở đại lý trên đảo Mirage",    ["cake land mobs & mirror dimension"] = "Quái ở Đảo Bánh và Thế Giới Gương",
    ["cancel"] = "Hủy",    ["change transparency can see"] = "Điều chỉnh độ trong suốt để dễ nhìn",    ["changebusostage"] = "Đổi cấp Haki vũ trang",
    ["chest"] = "Rương",    ["chest farming"] = "Nhặt rương",    ["chests"] = "Rương",
    ["chimney"] = "Ống khói",    ["chrismas event"] = "Sự kiện Giáng sinh",    ["christmas"] = "Giáng sinh",
    ["christmas event"] = "Sự kiện Giáng sinh",    ["clear selection"] = "Bỏ chọn",    ["close"] = "Đóng",
    ["combat"] = "Chiến đấu",    ["configuration"] = "Cấu hình",    ["confirm"] = "Xác nhận",
    ["copy"] = "Sao chép",    ["copy job id"] = "Sao chép Job ID",    ["current quest"] = "Nhiệm vụ hiện tại",
    ["dark"] = "Bóng tối",    ["dash no cooldown"] = "Lướt không hồi chiêu",    ["default"] = "Mặc định",
    ["delay"] = "Độ trễ",    ["disable leader board gui"] = "Ẩn bảng xếp hạng",    ["disabled"] = "Đã tắt",
    ["discord"] = "Discord",    ["distance"] = "Khoảng cách",    ["dojo"] = "Võ đường",
    ["done"] = "Xong",    ["double quest"] = "Nhiệm vụ kép",    ["dough"] = "Bột",
    ["dragon"] = "Rồng",    ["droco trial"] = "Thử thách Draco",    ["dungeon"] = "Hầm ngục",
    ["eat priority"] = "Ưu tiên ăn",    ["eats the priciest picked fruit you own"] = "Ăn trái đắt nhất bạn có trong danh sách",    ["eats the priciest picked fruit you own when"] = "Ăn trái đắt nhất đã chọn khi",
    ["eats the priciest picked fruit you own when available"] = "Ăn trái đắt nhất đã chọn khi có sẵn",    ["elite hunter"] = "Thợ săn tinh anh",    ["enable fly"] = "Bật bay",
    ["enabled"] = "Đã bật",    ["error while retrieving data."] = "Lỗi khi lấy dữ liệu.",    ["esp"] = "ESP",
    ["event"] = "Sự kiện",    ["events"] = "Sự kiện",    ["exp"] = "KN",
    ["farm"] = "Cày cuốc",    ["farm distance"] = "Khoảng cách cày",    ["farm method"] = "Phương thức cày",
    ["farm mode"] = "Chế độ cày",    ["farm order"] = "Thứ tự cày",    ["farm position"] = "Vị trí cày",
    ["farm priority"] = "Ưu tiên cày",    ["farm setup"] = "Cài đặt cày cuốc",    ["farming"] = "Cày cuốc",
    ["farming other"] = "Cày cuốc khác",    ["fast attack"] = "Đánh nhanh",    ["fighting style"] = "Võ thuật",
    ["fighting styles"] = "Võ thuật",    ["fights behind the mob"] = "Đánh từ sau lưng quái",    ["fights from above the mob"] = "Đánh quái từ trên cao",
    ["fights from below the mob"] = "Đánh quái từ bên dưới",    ["fights in front of the mob"] = "Đánh trực diện",    ["find, buy, raid & awaken"] = "Tìm, mua, đột kích và thức tỉnh",
    ["find, buy, raid and awaken"] = "Tìm, mua, đột kích và thức tỉnh",    ["find, buy, raid, awaken"] = "Tìm, mua, đột kích và thức tỉnh",    ["finder"] = "Tìm trái",
    ["fishing"] = "Câu cá",    ["fishing rod"] = "Cần câu",    ["flame"] = "Lửa",
    ["flies to every fruit that spawns and picks it"] = "Bay đến nhặt từng trái mới xuất hiện",    ["flies to every fruit that spawns and picks it up"] = "Bay đến nhặt từng trái mới xuất hiện",    ["found"] = "Đã tìm thấy",
    ["fragment"] = "Mảnh vỡ",    ["frozen dimension"] = "Không gian băng giá",    ["fruit"] = "Trái ác quỷ",
    ["fruit & raid"] = "Trái & Raid",    ["fruit & raid, dungeon"] = "Trái, đột kích và hầm ngục",    ["fruit & raids"] = "Trái & Raid",
    ["fruit and raid"] = "Trái ác quỷ và Raid",    ["fruit and raid, dungeon"] = "Trái, đột kích và hầm ngục",    ["fruit spawn"] = "Trái xuất hiện",
    ["fruit spawn notify"] = "Báo khi trái xuất hiện",    ["fruits"] = "Trái ác quỷ",    ["full moon"] = "Trăng tròn",
    ["fullmoon status"] = "Trạng thái trăng tròn",    ["general"] = "Chung",    ["get & upgrade items"] = "Lấy và nâng cấp đồ",
    ["get and upgrade items"] = "Lấy và nâng cấp đồ",    ["get fruit in inventory below 1m"] = "Lấy trái dưới 1 triệu trong kho",    ["gifts"] = "Quà",
    ["go to advanced fruit dealer"] = "Đến đại lý trái cao cấp",    ["godmode"] = "Bất tử",    ["gui"] = "Giao diện",
    ["gun"] = "Súng",    ["guns"] = "Súng",    ["haunted castle nearest mob rotation"] = "Luân phiên đánh quái gần nhất ở Lâu Đài Ma",
    ["heal"] = "Hồi máu",    ["home"] = "Trang chủ",    ["hop"] = "Đổi máy chủ",
    ["hop server"] = "Đổi máy chủ",    ["hop to lowest pings server"] = "Đổi sang máy chủ ping thấp nhất",    ["hop to lowest players"] = "Đổi sang máy chủ ít người nhất",
    ["ice"] = "Băng",    ["idle"] = "Đang chờ",    ["ignore same teams"] = "Bỏ qua cùng phe",
    ["in front"] = "Phía trước",    ["in stock"] = "Còn hàng",    ["infinite energy"] = "Năng lượng vô hạn",
    ["info"] = "Thông tin",    ["info and status"] = "Thông tin và trạng thái",    ["information"] = "Thông tin",
    ["input"] = "Nhập",    ["input job id"] = "Nhập Job ID",    ["instance energy [ inf ]"] = "Năng lượng vô hạn",
    ["instance mink v3 [ inf ]"] = "Mink V3 vô hạn",    ["instance observation range [ inf ]"] = "Tầm quan sát vô hạn",    ["instance soru [ inf ]"] = "Soru vô hạn",
    ["island"] = "Đảo",    ["islands"] = "Đảo",    ["items"] = "Vật phẩm",
    ["kill"] = "Hạ",    ["kill aura"] = "Tự diệt quái xung quanh",    ["kills"] = "Đã hạ",
    ["kitsune island"] = "Đảo Kitsune",    ["language"] = "Ngôn ngữ",    ["large"] = "Lớn",
    ["level"] = "Cấp",    ["level & mastery farm"] = "Cày cấp và thông thạo",    ["level always has something to do, so farms under it wait."] = "Cày cấp luôn có việc nên các mục bên dưới phải chờ.",
    ["level, targets & materials"] = "Cấp độ, mục tiêu và nguyên liệu",    ["level, targets and materials"] = "Cấp độ, mục tiêu và nguyên liệu",    ["light"] = "Ánh sáng",
    ["live world status and server diagnostics"] = "Trạng thái thế giới và thông tin máy chủ",    ["load"] = "Tải",    ["load config"] = "Tải cấu hình",
    ["loading"] = "Đang tải",    ["loading..."] = "Đang tải...",    ["local player"] = "Nhân vật",
    ["local player setting"] = "Cài đặt nhân vật",    ["lock"] = "Khóa",    ["locked"] = "Đã khóa",
    ["look moon + auto v3"] = "Nhìn trăng và tự bật V3",    ["magma"] = "Dung nham",    ["main"] = "Chính",
    ["main farming"] = "Cày cuốc chính",    ["mastery farming"] = "Cày thông thạo",    ["mastery health %"] = "Ngưỡng máu để cày thông thạo %",
    ["material farming"] = "Kiếm nguyên liệu",    ["materials"] = "Nguyên liệu",    ["melee"] = "Cận chiến",
    ["minutes until the next world fruit"] = "Số phút còn lại đến khi có trái mới",    ["mirage and race"] = "Đảo bí ẩn và tộc",    ["mirage island"] = "Đảo bí ẩn",
    ["misc"] = "Khác",    ["miscellaneous"] = "Khác",    ["moon phase"] = "Giai đoạn mặt trăng",
    ["move down"] = "Đưa xuống",    ["move up"] = "Đưa lên",    ["movement & positioning"] = "Di chuyển và vị trí",
    ["nearest distance"] = "Khoảng cách gần nhất",    ["nearest mob"] = "Quái gần nhất",    ["nearest mobs"] = "Quái gần nhất",
    ["next chalice / fist"] = "Chén thánh / Nắm đấm tiếp theo",    ["next fruit spawn"] = "Lần xuất hiện tiếp theo",    ["next night"] = "Đêm tiếp theo",
    ["next spawn"] = "Lần xuất hiện tiếp theo",    ["no"] = "Không",    ["no data"] = "Chưa có dữ liệu",
    ["no quest"] = "Chưa nhận nhiệm vụ",    ["no results"] = "Không có kết quả",    ["no results found"] = "Không tìm thấy kết quả",
    ["noclip"] = "Đi xuyên vật thể",    ["none"] = "Không có",    ["none visible"] = "Không thấy",
    ["normal"] = "Bình thường",    ["normal fruit stock"] = "Kho trái thường",    ["not found"] = "Không tìm thấy",
    ["not visible"] = "Không thấy",    ["notifications"] = "Thông báo",    ["off"] = "Tắt",
    ["offline"] = "Ngoại tuyến",    ["on"] = "Bật",    ["online"] = "Trực tuyến",
    ["open awakenings expert"] = "Mở chuyên gia thức tỉnh",    ["open title selection"] = "Mở chọn danh hiệu",    ["other"] = "Khác",
    ["out of stock"] = "Hết hàng",    ["pause"] = "Tạm dừng",    ["phoenix"] = "Phượng hoàng",
    ["pick a farm below"] = "Chọn mục cày bên dưới",    ["picks up every fruit on the map"] = "Nhặt tất cả trái trên bản đồ",    ["player"] = "Người chơi",
    ["player & pvp"] = "Người chơi & PvP",    ["player &amp; pvp"] = "Người chơi &amp; PvP",    ["player and pvp"] = "Người chơi và PvP",
    ["players"] = "Người chơi",    ["portal"] = "Cổng",    ["prehistoric"] = "Đảo tiền sử",
    ["prehistoric island"] = "Đảo tiền sử",    ["priority order"] = "Thứ tự ưu tiên",    ["pvp"] = "PVP",
    ["quake"] = "Chấn động",    ["quest"] = "Nhiệm vụ",    ["quest & enemy bring"] = "Nhiệm vụ và gom quái",
    ["quest accept..."] = "Nhận nhiệm vụ...",    ["quest and item"] = "Nhiệm vụ và vật phẩm",    ["quest farm"] = "Cày nhiệm vụ",
    ["quest farm..."] = "Cày nhiệm vụ...",    ["quest player"] = "Nhiệm vụ người chơi",    ["quest priority"] = "Ưu tiên nhiệm vụ",
    ["quest progression & nearest mob"] = "Theo nhiệm vụ và quái gần nhất",    ["quest, bring & positioning"] = "Nhiệm vụ, gom quái và vị trí",    ["quests"] = "Nhiệm vụ",
    ["race"] = "Tộc",    ["races"] = "Các tộc",    ["races v2 and v3"] = "Tộc V2 và V3",
    ["radius"] = "Bán kính",    ["raid"] = "Đột kích",    ["raid chip"] = "Chip đột kích",
    ["raids"] = "Đột kích",    ["rain fruits (client)"] = "Mưa trái ác quỷ (hiển thị cục bộ)",    ["ready"] = "Sẵn sàng",
    ["redeem all codes"] = "Nhập tất cả code",    ["refresh"] = "Làm mới",    ["rejoin"] = "Vào lại",
    ["rejoin server"] = "Vào lại máy chủ",    ["remove sky fog"] = "Xóa sương mù",    ["reset"] = "Đặt lại",
    ["reset config"] = "Đặt lại cấu hình",    ["reset order"] = "Đặt lại thứ tự",    ["resume"] = "Tiếp tục",
    ["rolls the blox fruit gacha whenever the"] = "Quay Gacha mỗi khi",    ["rolls the blox fruit gacha whenever the cooldown ends"] = "Quay Gacha ngay khi hết thời gian chờ",    ["rolls the blox fruit gacha whenever the cooldown is ready"] = "Quay Gacha ngay khi hết thời gian chờ",
    ["rolls the blox fruit gacha whenever the cooldown is up"] = "Quay Gacha ngay khi hết thời gian chờ",    ["running"] = "Đang chạy",    ["sand"] = "Cát",
    ["save"] = "Lưu",    ["save config"] = "Lưu cấu hình",    ["sea"] = "Biển",
    ["sea event"] = "Sự kiện biển",    ["sea events"] = "Sự kiện biển",    ["search"] = "Tìm kiếm",
    ["search anything..."] = "Tìm kiếm...",    ["search features"] = "Tìm chức năng",    ["search features..."] = "Tìm chức năng...",
    ["search menu"] = "Tìm trong menu",    ["search section or func"] = "Tìm chức năng",    ["search section or func..."] = "Tìm chức năng...",
    ["search section or function"] = "Tìm mục hoặc chức năng",    ["search section or functions"] = "Tìm mục hoặc chức năng",    ["search settings..."] = "Tìm cài đặt...",
    ["search..."] = "Tìm kiếm...",    ["searching"] = "Đang tìm…",    ["search…"] = "Tìm kiếm…",
    ["select"] = "Chọn",    ["select all"] = "Chọn tất cả",    ["select bait"] = "Chọn mồi câu",
    ["select boss"] = "Chọn boss",    ["select chip"] = "Chọn chip",    ["select fishing rod"] = "Chọn cần câu",
    ["select fruit"] = "Chọn trái",    ["select fruits"] = "Chọn trái",    ["select haki states"] = "Chọn cấp Haki",
    ["select island"] = "Chọn đảo",    ["select material"] = "Chọn nguyên liệu",    ["select mob"] = "Chọn quái",
    ["select raid"] = "Chọn đợt đột kích",    ["select weapon"] = "Chọn vũ khí",    ["sell"] = "Bán",
    ["server"] = "Máy chủ",    ["server hop"] = "Đổi máy chủ",    ["server list"] = "Danh sách máy chủ",
    ["server timer"] = "Thời gian máy chủ",    ["set marine team"] = "Chọn phe hải quân",    ["set pirate team"] = "Chọn phe hải tặc",
    ["setting"] = "Cài đặt",    ["settings"] = "Cài đặt",    ["shop"] = "Cửa hàng",
    ["shopping"] = "Cửa hàng",    ["silent aim"] = "Ngắm ngầm",    ["skill setup"] = "Cài đặt kỹ năng",
    ["slider"] = "Thanh kéo",    ["small"] = "Nhỏ",    ["snipe fruits"] = "Trái cần canh mua",
    ["speed"] = "Tốc độ",    ["speed fly mode"] = "Tốc độ bay",    ["start"] = "Bắt đầu",
    ["start raid"] = "Bắt đầu đột kích",    ["stats"] = "Chỉ số",    ["stats and esp"] = "Chỉ số và ESP",
    ["stats value"] = "Số điểm cộng",    ["status"] = "Trạng thái",    ["status and server"] = "Trạng thái và máy chủ",
    ["stock"] = "Đang bán",    ["stock fruit"] = "Trái đang bán",    ["stop"] = "Dừng",
    ["stopped"] = "Đã dừng",    ["swap drago race"] = "Đổi tộc Draco",    ["sword"] = "Kiếm",
    ["swords"] = "Kiếm",    ["talk with stone"] = "Nói chuyện với phiến đá",    ["teleport"] = "Dịch chuyển",
    ["teleport method"] = "Phương thức dịch chuyển",    ["tenz hub"] = "TENZ HUB",    ["the highest farm that is on and has something to do runs."] = "Trong các mục đã bật và có việc, mục trên cùng chạy trước.",
    ["the highest farm that is on and has something to do runs. level always has something to do, so farms under it wait."] = "Trong các mục đã bật và có việc, mục trên cùng chạy trước. Cày cấp luôn có việc nên các mục bên dưới phải chờ.",    ["theme"] = "Giao diện",    ["this session"] = "phiên này",
    ["tiki outpost mobs & eagle boss"] = "Quái ở Tiền Đồn Tiki và boss Đại Bàng",    ["time left"] = "Thời gian còn lại",    ["toast when a fruit spawns in the world"] = "Hiện thông báo khi có trái mới",
    ["toggle"] = "Bật / Tắt",    ["trading"] = "Giao dịch",    ["travel"] = "Di chuyển",
    ["tree elf"] = "Yêu tinh cây",    ["trial"] = "Thử thách",    ["trial race v4"] = "Thử thách tộc V4",
    ["turn on fast mode"] = "Bật chế độ nhanh",    ["turn on full bright"] = "Bật sáng tối đa",    ["turn on ice walk"] = "Bật đi trên băng",
    ["turn on increase boats"] = "Bật tăng tốc thuyền",    ["turn on low cpu"] = "Giảm tải CPU",    ["turn on rtx mode"] = "Bật chế độ RTX",
    ["turn on time"] = "Bật thời gian đã chọn",    ["turn on walk on water"] = "Bật đi trên nước",    ["tween speed"] = "Tốc độ di chuyển",
    ["tyrant eyes"] = "Mắt Tyrant",    ["ui scale"] = "Kích thước giao diện",    ["unlock"] = "Mở khóa",
    ["unlock all portals"] = "Mở tất cả cổng",    ["unlocked"] = "Đã mở khóa",    ["upgrade"] = "Nâng cấp",
    ["upgrade race"] = "Nâng cấp tộc",    ["use portal teleport"] = "Dùng cổng dịch chuyển",    ["visuals"] = "Hiển thị",
    ["volcano crafting"] = "Chế tạo núi lửa",    ["volcano event"] = "Sự kiện núi lửa",    ["wait"] = "Chờ",
    ["waiting"] = "Đang chờ",    ["walk to npc"] = "Đi tới NPC",    ["weapon"] = "Vũ khí",
    ["weapons"] = "Vũ khí",    ["world"] = "Thế giới",    ["world timer"] = "Thời gian thế giới",
    ["yes"] = "Có",
}

local PHRASES = {
    {"advanced fruit dealer", "đại lý trái nâng cao", "đại lý trái nâng cao"},    {"prehistoric island", "Đảo tiền sử", "đảo tiền sử"},
    {"sea event island", "đảo sự kiện biển", "đảo sự kiện biển"},    {"volcanic magnet", "nam châm núi lửa", "nam châm núi lửa"},
    {"legendary sword", "kiếm huyền thoại", "kiếm huyền thoại"},    {"advanced dealer", "đại lý nâng cao", "đại lý nâng cao"},
    {"temple of time", "đền thời gian", "đền thời gian"},    {"select players", "người chơi đã chọn", "người chơi đã chọn"},
    {"fishman karate", "Karate Người Cá", "karate người cá"},    {"mirage island", "Đảo bí ẩn", "đảo bí ẩn"},
    {"volcano event", "sự kiện núi lửa", "sự kiện núi lửa"},    {"highest point", "điểm cao nhất", "điểm cao nhất"},
    {"ancient clock", "đồng hồ cổ", "đồng hồ cổ"},    {"microchip law", "chip Law", "chip law"},
    {"mirage chest", "rương đảo bí ẩn", "rương đảo bí ẩn"},    {"player quest", "nhiệm vụ người chơi", "nhiệm vụ người chơi"},
    {"refund stats", "đặt lại chỉ số", "đặt lại chỉ số"},    {"look at moon", "nhìn trăng", "nhìn trăng"},
    {"electricclaw", "Vuốt Điện", "vuốt điện"},    {"dragon eggs", "trứng rồng", "trứng rồng"},
    {"dragon dojo", "võ đường rồng", "võ đường rồng"},    {"ancient one", "người cổ đại", "người cổ đại"},
    {"reroll race", "đổi tộc ngẫu nhiên", "đổi tộc ngẫu nhiên"},    {"next island", "đảo tiếp theo", "đảo tiếp theo"},
    {"teleport to", "dịch chuyển đến", "dịch chuyển đến"},    {"dragontalon", "Long Trảo", "long trảo"},
    {"dino bones", "xương khủng long", "xương khủng long"},    {"race doors", "cửa tộc", "cửa tộc"},
    {"haki color", "màu Haki", "màu haki"},    {"blox fruit", "trái ác quỷ", "trái ác quỷ"},
    {"pull lever", "kéo cần gạt", "kéo cần gạt"},    {"next night", "Đêm tiếp theo", "đêm tiếp theo"},
    {"aim method", "cách ngắm", "cách ngắm"},    {"safe mode", "chế độ an toàn", "chế độ an toàn"},
    {"raid chip", "chip Raid", "chip raid"},    {"awakening", "thức tỉnh", "thức tỉnh"},
    {"black leg", "Hắc Cước", "hắc cước"},    {"tween to", "di chuyển đến", "di chuyển đến"},
    {"complete", "hoàn thành", "hoàn thành"},    {"teleport", "dịch chuyển", "dịch chuyển"},
    {"spectate", "quan sát", "quan sát"},    {"material", "nguyên liệu", "nguyên liệu"},
    {"distance", "khoảng cách", "khoảng cách"},    {"upgrade", "nâng cấp", "nâng cấp"},
    {"collect", "thu thập", "thu thập"},    {"defense", "phòng thủ", "phòng thủ"},
    {"mastery", "thông thạo", "thông thạo"},    {"fishing", "câu cá", "câu cá"},
    {"refresh", "làm mới", "làm mới"},    {"disable", "tắt", "tắt"},
    {"fishman", "người cá", "người cá"},    {"select", "Chọn", "chọn"},
    {"random", "quay ngẫu nhiên", "quay ngẫu nhiên"},    {"travel", "đến", "đến"},
    {"status", "trạng thái", "trạng thái"},    {"player", "người chơi", "người chơi"},
    {"flower", "hoa", "hoa"},    {"island", "đảo", "đảo"},
    {"swords", "kiếm", "kiếm"},    {"enable", "bật", "bật"},
    {"attack", "tấn công", "tấn công"},    {"skills", "kỹ năng", "kỹ năng"},
    {"health", "máu", "máu"},    {"weapon", "vũ khí", "vũ khí"},
    {"method", "phương thức", "phương thức"},    {"start", "bắt đầu", "bắt đầu"},
    {"train", "luyện", "luyện"},    {"craft", "chế tạo", "chế tạo"},
    {"store", "cất", "cất"},    {"tween", "di chuyển", "di chuyển"},
    {"chest", "rương", "rương"},    {"fruit", "trái ác quỷ", "trái ác quỷ"},
    {"berry", "quả mọng", "quả mọng"},    {"melee", "võ thuật", "võ thuật"},
    {"sword", "kiếm", "kiếm"},    {"reset", "đặt lại", "đặt lại"},
    {"false", "Không", "không"},    {"level", "cấp độ", "cấp độ"},
    {"skill", "kỹ năng", "kỹ năng"},    {"speed", "tốc độ", "tốc độ"},
    {"quest", "nhiệm vụ", "nhiệm vụ"},    {"patch", "vá", "vá"},
    {"after", "sau", "sau"},    {"human", "người", "người"},
    {"angel", "thiên thần", "thiên thần"},    {"geppo", "nhảy trên không", "nhảy trên không"},
    {"auto", "Tự động", "tự động"},    {"find", "tìm", "tìm"},
    {"kill", "tiêu diệt", "tiêu diệt"},    {"drop", "thả", "thả"},
    {"gear", "bánh răng", "bánh răng"},    {"true", "Có", "có"},
    {"moon", "Trăng", "trăng"},    {"exit", "lối thoát", "lối thoát"},
    {"time", "thời gian", "thời gian"},    {"open", "mở", "mở"},
    {"farm", "cày", "cày"},    {"boss", "boss", "boss"},
    {"fast", "nhanh", "nhanh"},    {"boat", "thuyền", "thuyền"},
    {"stop", "dừng", "dừng"},    {"when", "khi", "khi"},
    {"buso", "Haki vũ trang", "haki vũ trang"},    {"soru", "lướt nhanh", "lướt nhanh"},
    {"buy", "mua", "mua"},    {"esp", "ESP", "esp"},
    {"gun", "súng", "súng"},    {"get", "lấy", "lấy"},
    {"sea", "Biển", "biển"},    {"hop", "đổi máy chủ", "đổi máy chủ"},
    {"all", "tất cả", "tất cả"},    {"ken", "Haki quan sát", "haki quan sát"},
}

local transCache, cacheCount = {}, 0

local function translate(s)
    if CONFIG.LANGUAGE ~= "vi" then return s end
    if type(s) ~= "string" or s == "" then return s end

    local cached = transCache[s]
    if cached then return cached end

    local trim = s:match("^%s*(.-)%s*$")
    if trim == "" then return s end

    local out = s
    local hit = DICT[vlower(trim)]
    if hit then
        out = hit
    else
        local lowOut = vlower(out)
        for i = 1, #PHRASES do
            local p = PHRASES[i]
            local eng = p[1]
            local vi  = p[2]
            local vivi = p[3] or p[1]
            local start = 1
            while true do
                local idx = lowOut:find(eng, start, true)
                if not idx then break end
                local afterIdx = idx + #eng
                local b = (idx > 1) and out:byte(idx - 1) or nil
                local a = out:byte(afterIdx)
                local bAlpha = b ~= nil and ((b >= 65 and b <= 90) or (b >= 97 and b <= 122))
                local aAlpha = a ~= nil and ((a >= 65 and a <= 90) or (a >= 97 and a <= 122))
                if not bAlpha and not aAlpha then
                    out = out:sub(1, idx - 1) .. vi .. out:sub(afterIdx)
                    lowOut = lowOut:sub(1, idx - 1) .. vivi .. lowOut:sub(afterIdx)
                    start = idx + #vi
                else
                    start = idx + 1
                end
            end
        end
    end

    cacheCount = cacheCount + 1
    if cacheCount > 4000 then
        transCache = {}
        cacheCount = 0
    end
    transCache[s] = out
    return out
end

-- =====================================================================
--  6. ÁNH XẠ MÀU GỐC -> BẢNG MÀU MỚI
-- =====================================================================
local function accentFor(h)
    if h >= 0.20 and h < 0.45 then return C.ok end
    if h >= 0.45 and h < 0.68 then return C.accent end
    if h >= 0.68 and h < 0.93 then return C.accent2 end
    return C.danger
end

local function mapSurface(c, big)
    local h, s, v = c:ToHSV()
    if s < 0.22 then
        if v < 0.075 then return C.bg end
        if v < 0.19 then return C.surface end
        if v < 0.34 then return C.surface2 end
        return C.card
    end
    local a = accentFor(h)
    if big or v < 0.5 then
        return C.surface:Lerp(a, big and 0.16 or 0.28)
    end
    return a
end

local function mapTextColor(c)
    local h, s, v = c:ToHSV()
    if s < 0.22 then
        if v >= 0.30 and v < 0.62 then return C.muted end
        return C.text
    end
    return accentFor(h):Lerp(Color3.new(1, 1, 1), 0.35)
end

-- =====================================================================
--  7. VIỆT HÓA CHỮ ĐỘNG (theo dõi mọi TextLabel/TextButton/TextBox)
-- =====================================================================
local TOGGLE_ON = {
    ["on"] = true, ["bật"] = true, ["Bật"] = true, ["enabled"] = true,
    ["đã bật"] = true, ["Đã bật"] = true, ["đang bật"] = true, ["Đang bật"] = true,
}
local TOGGLE_OFF = {
    ["off"] = true, ["tắt"] = true, ["Tắt"] = true, ["disabled"] = true,
    ["đã tắt"] = true, ["Đã tắt"] = true, ["đang tắt"] = true, ["Đang tắt"] = true,
}

local function toggleLook(o, shown)
    if not o:IsA("TextButton") then return end
    local t = trimText(shown)
    if TOGGLE_ON[t] then
        setProp(o, "BackgroundColor3", C.surface2:Lerp(C.ok, 0.30), false)
    elseif TOGGLE_OFF[t] then
        setProp(o, "BackgroundColor3", C.surface2, false)
    end
end

local function trackText(o)
    if tracked[o] then return end
    local key = "Text"
    if o:IsA("TextBox") then key = "PlaceholderText" end
    local raw = o[key]
    if type(raw) ~= "string" then return end

    local r = { key = key, original = raw, writing = false }
    tracked[o] = r
    trackedCount = trackedCount + 1
    restores[#restores + 1] = { obj = o, prop = key, val = raw }

    local function applyText()
        local want = translate(r.original)
        if o[key] ~= want then
            r.writing = true
            pcall(function() o[key] = want end)
            r.writing = false
        end
        if o:IsA("TextButton") then
            toggleLook(o, want)
        end
    end

    applyText()

    local ok, conn = pcall(function()
        return o:GetPropertyChangedSignal(key):Connect(function()
            if r.writing or tracked[o] ~= r then return end
            r.original = tostring(o[key])
            applyText()
        end)
    end)
    if ok and conn then addConn(conn) end
end

-- =====================================================================
--  8. GIAO DIỆN ĐIỀU KHIỂN CỦA TEDDY HUB PRO
-- =====================================================================
local dock, panel, searchBox, resultsFrame, statusLabel, fpsLabel
local toastFrame, toastLabel
local toastSeq = 0

local function toast(msg)
    if not ourGui or not toastLabel then return end
    toastSeq = toastSeq + 1
    local my = toastSeq
    if toastFrame then toastFrame.Visible = true end
    toastLabel.Text = tostring(msg or "")
    task.delay(3.5, function()
        if toastSeq == my and toastFrame then toastFrame.Visible = false end
    end)
end

local function setStatus(msg)
    if statusLabel then statusLabel.Text = tostring(msg or "") end
end

local function isOurs(o)
    if not o then return false end
    if o == ourGui then return true end
    if o:GetAttribute("THP") then return true end
    local p = o.Parent
    local depth = 0
    while p and depth < 4 do
        if p == ourGui then return true end
        if p:GetAttribute("THP") then return true end
        p = p.Parent
        depth = depth + 1
    end
    return false
end

local function clickButton(btn)
    if not btn or not btn.Parent then return false end
    if type(firesignal) == "function" then
        local ok = pcall(firesignal, btn.MouseButton1Click)
        if ok then return true end
    end
    if type(getconnections) == "function" then
        local ok, fired = pcall(function()
            local list = getconnections(btn.MouseButton1Click) or {}
            local n = 0
            for _, c in ipairs(list) do
                if c.Fire then
                    c:Fire()
                    n = n + 1
                end
            end
            return n > 0
        end)
        if ok and fired then return true end
    end
    local ok = pcall(function()
        local vim = game:GetService("VirtualInputManager")
        local p, s = btn.AbsolutePosition, btn.AbsoluteSize
        local x, y = p.X + s.X * 0.5, p.Y + s.Y * 0.5
        vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.03)
        vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
    return ok
end

local function esc(s)
    s = tostring(s or "")
    s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    return s
end

local function clearResults()
    if not resultsFrame then return end
    for _, c in ipairs(resultsFrame:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end
end

local function buildIndex()
    local list = {}
    if not hubRoot or not hubRoot.Parent then return list end
    local ok, desc = pcall(function() return hubRoot:GetDescendants() end)
    if not ok then return list end
    for _, o in ipairs(desc) do
        if o:IsA("TextButton") and o ~= dock then
            local raw = (tracked[o] and tracked[o].original) or o.Text
            if type(raw) == "string" and #raw > 0 then
                local plain = raw:gsub("<[^>]->", ""):match("^%s*(.-)%s*$")
                if plain and #plain >= 2 and #plain <= 90 then
                    local vi = translate(plain)
                    list[#list + 1] = {
                        btn = o, orig = plain, vi = vi,
                        k1 = normSearch(plain), k2 = normSearch(vi),
                    }
                end
            end
        end
    end
    return list
end

local function renderResults(query)
    if not resultsFrame then return end
    clearResults()

    local words = {}
    for w in tostring(query or ""):gmatch("%S+") do
        local nw = normSearch(w)
        if nw ~= "" then words[#words + 1] = nw end
    end

    local list = buildIndex()
    local shown = 0

    for _, item in ipairs(list) do
        local match = true
        if #words > 0 then
            local joined = item.k1 .. " " .. item.k2
            for _, w in ipairs(words) do
                if not joined:find(w, 1, true) then
                    match = false
                    break
                end
            end
        end
        if match then
            shown = shown + 1
            if shown <= 80 then
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, -2, 0, 36)
                b.BackgroundColor3 = C.card
                b.BackgroundTransparency = 0.15
                b.BorderSizePixel = 0
                b.AutoButtonColor = false
                b.Text = ""
                b.Parent = resultsFrame

                local bc = Instance.new("UICorner")
                bc.CornerRadius = UDim.new(0, 10)
                bc.Parent = b

                local lbl = Instance.new("TextLabel")
                lbl.BackgroundTransparency = 1
                lbl.Position = UDim2.fromOffset(12, 0)
                lbl.Size = UDim2.new(1, -24, 1, 0)
                lbl.Font = Enum.Font.GothamMedium
                lbl.TextSize = 13
                lbl.TextColor3 = C.text
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.RichText = true
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                if item.orig ~= item.vi then
                    lbl.Text = "<b>" .. esc(item.vi) .. "</b>  <font color=\"#94A6CE\">" .. esc(item.orig) .. "</font>"
                else
                    lbl.Text = "<b>" .. esc(item.vi) .. "</b>"
                end
                lbl.Parent = b

                local target = item.btn
                local shownName = item.vi
                b.MouseButton1Click:Connect(function()
                    local ok = clickButton(target)
                    if ok then
                        setStatus("Đã chọn: " .. shownName)
                    else
                        setStatus("Không bấm được: " .. shownName)
                    end
                end)
            end
        end
    end

    if shown == 0 then
        if #words == 0 then
            setStatus("Gõ để tìm nhanh tính năng…")
        else
            setStatus("Không tìm thấy tính năng nào.")
        end
    else
        setStatus("Tìm thấy " .. tostring(shown) .. " tính năng · bấm để bật/tắt")
    end
end

local function makeDraggable(target, handle)
    local state = { moved = false }
    local dragging, winStart, startPos = false, nil, nil

    addConn(handle.InputBegan:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            dragging = true
            state.moved = false
            winStart = target.Position
            startPos = input.Position
        end
    end))

    addConn(handle.InputEnded:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    addConn(UserInputService.InputChanged:Connect(function(input)
        if not dragging or not winStart then return end
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
            local dx = input.Position.X - startPos.X
            local dy = input.Position.Y - startPos.Y
            if math.abs(dx) + math.abs(dy) > 6 then state.moved = true end
            target.Position = UDim2.new(
                winStart.X.Scale, winStart.X.Offset + dx,
                winStart.Y.Scale, winStart.Y.Offset + dy
            )
        end
    end))

    return state
end

local function newLabel(parent, text, size, color, bold)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text or ""
    l.TextSize = size or 13
    l.TextColor3 = color or C.text
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function newButton(parent, text, size)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = C.surface2
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Text = text or ""
    b.TextSize = size or 12
    b.Font = Enum.Font.GothamBold
    b.TextColor3 = C.text
    b.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 10)
    c.Parent = b
    local s = Instance.new("UIStroke")
    s.Color = C.line
    s.Transparency = 0.55
    s.Thickness = 1
    s.Parent = b
    return b
end

local stripGradients
local applyLightPass
local showPanel

local function buildHud()
    ourGui = Instance.new("ScreenGui")
    ourGui.Name = "TeddyHubProUI"
    ourGui.ResetOnSpawn = false
    ourGui.IgnoreGuiInset = true
    ourGui.DisplayOrder = 10000
    ourGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ourGui.Parent = playerGui

    -- Nút nổi ⚡
    dock = Instance.new("TextButton")
    dock.Name = "THProDock"
    dock.Size = UDim2.fromOffset(46, 46)
    dock.Position = UDim2.new(0, 8, 0.36, 0)
    dock.BackgroundColor3 = C.surface
    dock.BackgroundTransparency = 0.02
    dock.BorderSizePixel = 0
    dock.AutoButtonColor = false
    dock.Text = "⚡"
    dock.TextSize = 20
    dock.Font = Enum.Font.GothamBold
    dock.TextColor3 = C.accent
    dock.Parent = ourGui

    local dc = Instance.new("UICorner")
    dc.CornerRadius = UDim.new(1, 0)
    dc.Parent = dock
    local ds = Instance.new("UIStroke")
    ds.Color = C.accent
    ds.Transparency = 0.45
    ds.Thickness = 1.5
    ds.Parent = dock

    local dockDrag = makeDraggable(dock, dock)
    dock.MouseButton1Click:Connect(function()
        if dockDrag.moved then
            dockDrag.moved = false
            return
        end
        showPanel()
    end)

    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    local W = math.clamp(vp.X - 40, 260, 350)
    local H = math.clamp(vp.Y - 90, 300, 470)

    panel = Instance.new("Frame")
    panel.Name = "THProPanel"
    panel.Size = UDim2.fromOffset(W, H)
    panel.Position = UDim2.new(0.5, -W * 0.5, 0.5, -H * 0.5)
    panel.BackgroundColor3 = C.bg
    panel.BackgroundTransparency = 0.03
    panel.BorderSizePixel = 0
    panel.Visible = false
    panel.Parent = ourGui

    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(0, 16)
    pc.Parent = panel
    local ps = Instance.new("UIStroke")
    ps.Color = C.accent2
    ps.Transparency = 0.45
    ps.Thickness = 1.2
    ps.Parent = panel

    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 48)
    header.BackgroundTransparency = 1
    header.Active = true
    header.Parent = panel

    local title = newLabel(header, "⚡ " .. CONFIG.BRAND, 15, C.text, true)
    title.Position = UDim2.fromOffset(14, 7)
    title.Size = UDim2.new(1, -86, 0, 20)

    local sub = newLabel(header, CONFIG.BRAND_SUB, 10, C.muted, false)
    sub.Position = UDim2.fromOffset(14, 27)
    sub.Size = UDim2.new(1, -86, 0, 14)

    fpsLabel = newLabel(header, "", 11, C.accent, true)
    fpsLabel.Position = UDim2.new(1, -72, 0, 8)
    fpsLabel.Size = UDim2.fromOffset(60, 16)
    fpsLabel.TextXAlignment = Enum.TextXAlignment.Right

    makeDraggable(panel, header)

    searchBox = Instance.new("TextBox")
    searchBox.Name = "Search"
    searchBox.Position = UDim2.fromOffset(12, 52)
    searchBox.Size = UDim2.new(1, -24, 0, 38)
    searchBox.BackgroundColor3 = C.surface2
    searchBox.BorderSizePixel = 0
    searchBox.Text = ""
    searchBox.PlaceholderText = "Tìm tính năng: farm, cá, trái, raid…"
    searchBox.PlaceholderColor3 = C.muted
    searchBox.TextColor3 = C.text
    searchBox.TextSize = 14
    searchBox.Font = Enum.Font.GothamMedium
    searchBox.ClearButtonEnabled = true
    searchBox.Parent = panel

    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(0, 10)
    sc.Parent = searchBox
    local ss = Instance.new("UIStroke")
    ss.Color = C.line
    ss.Transparency = 0.5
    ss.Thickness = 1
    ss.Parent = searchBox

    statusLabel = newLabel(panel, "Gõ để tìm nhanh tính năng…", 11, C.muted, false)
    statusLabel.Position = UDim2.fromOffset(14, 94)
    statusLabel.Size = UDim2.new(1, -28, 0, 14)

    resultsFrame = Instance.new("ScrollingFrame")
    resultsFrame.Name = "Results"
    resultsFrame.Position = UDim2.fromOffset(12, 112)
    resultsFrame.Size = UDim2.new(1, -24, 1, -(112 + 58))
    resultsFrame.BackgroundTransparency = 1
    resultsFrame.BorderSizePixel = 0
    resultsFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    resultsFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    resultsFrame.ScrollBarThickness = 4
    resultsFrame.ScrollBarImageColor3 = C.accent
    resultsFrame.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = resultsFrame

    local footer = Instance.new("Frame")
    footer.Name = "Footer"
    footer.Position = UDim2.new(0, 12, 1, -50)
    footer.Size = UDim2.new(1, -24, 0, 40)
    footer.BackgroundTransparency = 1
    footer.Parent = panel

    local bw = (W - 24 - 12) / 3

    local lightBtn = newButton(footer, "Chế độ nhẹ", 11)
    lightBtn.Position = UDim2.fromOffset(0, 4)
    lightBtn.Size = UDim2.fromOffset(bw, 32)
    lightBtn.TextColor3 = C.accent
    lightBtn.MouseButton1Click:Connect(function()
        lightMode = true
        if applyLightPass then applyLightPass() end
        if stripGradients then stripGradients() end
        lightBtn.Text = "Đã bật nhẹ"
        setStatus("Đã bật chế độ nhẹ (bỏ gradient + blur)")
    end)

    local menuBtn = newButton(footer, "Ẩn / Hiện", 11)
    menuBtn.Position = UDim2.fromOffset(bw + 6, 4)
    menuBtn.Size = UDim2.fromOffset(bw, 32)
    menuBtn.MouseButton1Click:Connect(function()
        if hubRoot and hubRoot.Parent then
            pcall(function() hubRoot.Enabled = not hubRoot.Enabled end)
            setStatus(hubRoot.Enabled and "Đã hiện menu Teddy Hub" or "Đã ẩn menu Teddy Hub")
        else
            setStatus("Chưa thấy menu Teddy Hub")
        end
    end)

    local restoreBtn = newButton(footer, "Khôi phục", 11)
    restoreBtn.Position = UDim2.fromOffset((bw + 6) * 2, 4)
    restoreBtn.Size = UDim2.fromOffset(bw, 32)
    restoreBtn.TextColor3 = C.danger
    restoreBtn.MouseButton1Click:Connect(function()
        if type(ENV.TeddyHubProCleanup) == "function" then
            pcall(ENV.TeddyHubProCleanup)
        end
    end)

    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        renderResults(searchBox.Text)
    end)

    -- Thông báo nổi
    toastFrame = Instance.new("Frame")
    toastFrame.Name = "THProToast"
    toastFrame.AnchorPoint = Vector2.new(0.5, 0)
    toastFrame.Position = UDim2.new(0.5, 0, 0, 20)
    toastFrame.Size = UDim2.fromOffset(300, 38)
    toastFrame.BackgroundColor3 = C.surface
    toastFrame.BackgroundTransparency = 0.03
    toastFrame.BorderSizePixel = 0
    toastFrame.Visible = false
    toastFrame.Parent = ourGui

    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 12)
    tc.Parent = toastFrame
    local ts = Instance.new("UIStroke")
    ts.Color = C.accent
    ts.Transparency = 0.5
    ts.Thickness = 1
    ts.Parent = toastFrame

    toastLabel = newLabel(toastFrame, "", 12, C.text, true)
    toastLabel.Size = UDim2.new(1, -16, 1, 0)
    toastLabel.Position = UDim2.fromOffset(8, 0)
    toastLabel.TextXAlignment = Enum.TextXAlignment.Center
end

function showPanel(force)
    if not panel then return end
    if force == nil then
        panel.Visible = not panel.Visible
    else
        panel.Visible = force and true or false
    end
    if panel.Visible then
        if searchBox then
            searchBox.Text = ""
            task.defer(function()
                if searchBox then pcall(function() searchBox:CaptureFocus() end) end
            end)
        end
        renderResults("")
    end
end

-- =====================================================================
--  9. CHẾ ĐỘ NHẸ (BỎ GRADIENT + TẮT BLUR)
-- =====================================================================
local lightingConn = nil

function applyLightPass()
    if not lightMode then return end
    local ok, desc = pcall(function() return Lighting:GetDescendants() end)
    if ok then
        for _, o in ipairs(desc) do
            if o:IsA("BlurEffect") then
                pcall(function() o.Enabled = false end)
            end
        end
    end
    if not lightingConn then
        lightingConn = Lighting.DescendantAdded:Connect(function(o)
            if not lightMode then return end
            if o:IsA("BlurEffect") then
                task.defer(function() pcall(function() o.Enabled = false end) end)
            end
        end)
        addConn(lightingConn)
    end
end

function stripGradients()
    if not hubRoot or not hubRoot.Parent then return end
    local ok, desc = pcall(function() return hubRoot:GetDescendants() end)
    if not ok then return end
    local list = {}
    for _, o in ipairs(desc) do
        if o:IsA("UIGradient") then list[#list + 1] = o end
    end
    for _, o in ipairs(list) do
        pcall(function() o:Destroy() end)
    end
end

-- =====================================================================
--  10. ENGINE LÀM MỚI GIAO DIỆN
-- =====================================================================
local function styleSurface(o)
    local okSz, sz = pcall(function() return o.AbsoluteSize end)
    if not okSz then sz = Vector2.new(0, 0) end
    local big = sz.X >= 280 and sz.Y >= 150

    local okBg, bg = pcall(function() return o.BackgroundColor3 end)
    if okBg then
        local trans = o.BackgroundTransparency or 0
        if trans < 0.97 then
            setProp(o, "BackgroundColor3", mapSurface(bg, big), true)
        end
    end
    setProp(o, "BorderSizePixel", 0, true)

    local transNow = o.BackgroundTransparency or 0
    if transNow < 0.97 and sz.X >= 22 and sz.Y >= 16 and not o:FindFirstChildOfClass("UICorner") then
        local radius = 10
        if big then
            radius = 14
        elseif sz.Y <= 20 then
            radius = 6
        end
        local c = Instance.new("UICorner")
        c.Name = "THProCorner"
        c:SetAttribute("THP", true)
        c.CornerRadius = UDim.new(0, radius)
        c.Parent = o
        keep(c)
    end

    if strokeBudget > 0
        and transNow < 0.6
        and sz.X >= 70 and sz.Y >= 24
        and sz.X <= 1200 and sz.Y <= 800
        and not o:FindFirstChildWhichIsA("UIStroke") then
        strokeBudget = strokeBudget - 1
        local s = Instance.new("UIStroke")
        s.Name = "THProStroke"
        s:SetAttribute("THP", true)
        s.Color = C.line
        s.Transparency = 0.55
        s.Thickness = 1
        s.Parent = o
        keep(s)
    end
end

local function styleText(o)
    local isBtn = o:IsA("TextButton")
    local wantFont = isBtn and Enum.Font.GothamBold or Enum.Font.GothamMedium
    if o.Font ~= wantFont then
        setProp(o, "Font", wantFont, true)
    end

    local okC, col = pcall(function() return o.TextColor3 end)
    if okC and col then
        setProp(o, "TextColor3", mapTextColor(col), true)
    end

    if (o.TextStrokeTransparency or 0) < 1 then
        setProp(o, "TextStrokeTransparency", 1, true)
    end

    if not o.TextScaled then
        local n = tonumber(o.TextSize) or 14
        local target = math.clamp(math.floor(n * CONFIG.TEXT_SCALE + 1), CONFIG.MIN_TEXT, CONFIG.MAX_TEXT)
        if target ~= n then
            setProp(o, "TextSize", target, true)
        end
    end

    trackText(o)
end

local function styleObject(o)
    if not o or styled[o] or isOurs(o) then return end
    styled[o] = true

    pcall(function()
        local cls = o.ClassName
        if cls == "UIStroke" then
            setProp(o, "Color", C.line, true)
        elseif cls == "UIGradient" then
            if lightMode then
                pcall(function() o:Destroy() end)
            end
        elseif cls == "Frame" or cls == "CanvasGroup" then
            styleSurface(o)
        elseif cls == "ScrollingFrame" then
            styleSurface(o)
            setProp(o, "ScrollBarThickness", 4, true)
            setProp(o, "ScrollBarImageColor3", C.accent, true)
        elseif cls == "TextLabel" then
            styleSurface(o)
            styleText(o)
        elseif cls == "TextButton" then
            styleSurface(o)
            styleText(o)
        elseif cls == "ImageButton" then
            styleSurface(o)
        elseif cls == "TextBox" then
            styleSurface(o)
            setProp(o, "TextColor3", C.text, true)
            setProp(o, "PlaceholderColor3", C.muted, true)
            setProp(o, "TextSize", math.max(tonumber(o.TextSize) or 13, 13), true)
            trackText(o)
        end
    end)
end

local function styleTree(root)
    local ok, list = pcall(function() return root:GetDescendants() end)
    if not ok then return end
    for i = 1, #list do
        styleObject(list[i])
        if i % 30 == 0 then
            task.wait()
        end
    end
end

-- =====================================================================
--  11. NHẬN DIỆN MENU TEDDY HUB
-- =====================================================================
local ANCHORS = {
    ["main farming"] = true,
    ["quest and item"] = true,
    ["volcano event"] = true,
    ["mirage and race"] = true,
    ["fruit and raid"] = true,
    ["stats and esp"] = true,
    ["sea event"] = true,
    ["auto christmas"] = true,
    ["farming other"] = true,
    ["info and status"] = true,
    ["local player"] = true,
    ["mirage and race, local player"] = true,
}

local function normText(s)
    s = tostring(s or "")
    s = s:gsub("<[^>]->", "")
    s = s:gsub("%s+", " ")
    s = s:match("^%s*(.-)%s*$") or ""
    return vlower(s)
end

local function isHubGui(g)
    if not g or g == ourGui then return false end
    if not g:IsA("ScreenGui") then return false end

    local gn = vlower(g.Name or "")
    if gn:match("^keyserverui") then return false end
    if gn:find("teddyhubpro", 1, true) then return false end

    local compact = gn:gsub("[^%w]", "")
    if compact:find("teddy", 1, true) then return true end

    local ok, desc = pcall(function() return g:GetDescendants() end)
    if not ok then return false end

    local hits, checked = 0, 0
    for _, o in ipairs(desc) do
        if o:IsA("TextLabel") or o:IsA("TextButton") then
            checked = checked + 1
            local s = normText(o.Text)
            if s:find("teddy", 1, true) then return true end
            if ANCHORS[s] then
                hits = hits + 1
                if hits >= 2 then return true end
            end
            if checked >= 400 then break end
        end
    end
    return false
end

local function guiRoots()
    local list = {}
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then list[#list + 1] = cg end
    if playerGui then list[#list + 1] = playerGui end
    if type(gethui) == "function" then
        local ok2, h = pcall(gethui)
        if ok2 and typeof(h) == "Instance" then list[#list + 1] = h end
    end
    return list
end

local function findHubGui()
    for _, root in ipairs(guiRoots()) do
        local ok, kids = pcall(function() return root:GetChildren() end)
        if ok then
            for _, g in ipairs(kids) do
                if isHubGui(g) then return g end
            end
        end
    end
    return nil
end

-- =====================================================================
--  12. ÁP DỤNG LÀM MỚI
-- =====================================================================
local function applyOverhaul(gui)
    if not gui or applied[gui] then return end
    applied[gui] = true
    hubRoot = gui
    setStatus("Đang làm mới giao diện…")

    local c = gui.DescendantAdded:Connect(function(o)
        if isOurs(o) or styled[o] then return end
        task.defer(function()
            if o.Parent and not styled[o] then
                styleObject(o)
            end
        end)
    end)
    addConn(c)

    task.spawn(function()
        styleTree(gui)
        if lightMode then
            stripGradients()
            applyLightPass()
        end
        setStatus("Sẵn sàng · " .. tostring(trackedCount) .. " chữ đã Việt hóa")
        toast("⚡ " .. CONFIG.BRAND .. " đã sẵn sàng")
    end)
end

-- =====================================================================
--  13. DỌN DẸP (KHÔI PHỤC GIAO DIỆN GỐC)
-- =====================================================================
local function cleanup()
    if ENV.TeddyHubProCleanup ~= cleanup then return end

    for i = #restores, 1, -1 do
        local r = restores[i]
        if r.obj and r.obj.Parent then
            pcall(function() r.obj[r.prop] = r.val end)
        end
    end
    restores = {}

    for i = #created, 1, -1 do
        pcall(function() created[i]:Destroy() end)
    end
    created = {}

    for i = #conns, 1, -1 do
        pcall(function() conns[i]:Disconnect() end)
    end
    conns = {}

    for o, r in pairs(tracked) do
        if o and o.Parent then
            pcall(function() o[r.key] = r.original end)
        end
    end
    tracked = {}

    if ourGui then
        pcall(function() ourGui:Destroy() end)
    end
    ourGui = nil
    ENV.TeddyHubProCleanup = nil
end

ENV.TeddyHubProCleanup = cleanup

-- =====================================================================
--  14. KHỞI ĐỘNG
-- =====================================================================
local function boot()
    buildHud()

    -- FPS
    if CONFIG.SHOW_FPS then
        local frames = 0
        addConn(RunService.RenderStepped:Connect(function()
            frames = frames + 1
        end))
        task.spawn(function()
            while ourGui and ourGui.Parent do
                task.wait(1)
                if fpsLabel then
                    fpsLabel.Text = tostring(frames) .. " FPS"
                end
                frames = 0
            end
        end)
    end

    -- Tự tải hub gốc
    if CONFIG.AUTO_LOAD_HUB then
        task.spawn(function()
            local ok = pcall(function()
                local src = game:HttpGet(CONFIG.HUB_LOADER)
                if type(src) ~= "string" or #src < 10 then
                    error("empty loader")
                end
                local fn, e = loadstring(src)
                if not fn then
                    error(e or "loadstring failed")
                end
                fn()
            end)
            if not ok then
                setStatus("Chưa tải được hub gốc — hãy chạy hub trước rồi chạy lại script này.")
            end
        end)
    end

    -- Chờ menu Teddy Hub xuất hiện
    task.spawn(function()
        local waited = 0
        while ourGui and ourGui.Parent do
            if hubRoot and not hubRoot.Parent then
                hubRoot = nil
            end
            if hubRoot then break end
            local g = findHubGui()
            if g then
                applyOverhaul(g)
                break
            end
            task.wait(1)
            waited = waited + 1
            if waited == 12 then
                setStatus("Đang chờ menu Teddy Hub mở ra…")
            end
        end
    end)

    -- Menu mở lại sau khi hồi sinh / tải lại
    addConn(playerGui.ChildAdded:Connect(function(o)
        if o ~= ourGui and o:IsA("ScreenGui") and isHubGui(o) then
            task.defer(function()
                if not applied[o] then
                    applyOverhaul(o)
                end
            end)
        end
    end))

    applyLightPass()
end

boot()
