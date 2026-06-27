-- Jabar Hub • Otomatis Buat Marshmallow
-- Fitur: Otomatis ambil bahan + tekan E + masak + ambil hasil
if not game:IsLoaded() then game.Loaded:Wait() end

-- Layanan Roblox
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

-- Hapus tampilan lama jika ada
if CoreGui:FindFirstChild("JabarHub") then
    CoreGui.JabarHub:Destroy()
    task.wait(0.2)
end

-- ==============================================
-- TAMPILAN ANTARMUKA
-- ==============================================
local JabarHub = Instance.new("ScreenGui")
JabarHub.Name = "JabarHub"
JabarHub.ResetOnSpawn = false
JabarHub.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
JabarHub.Parent = CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 340, 0, 360)
MainFrame.Position = UDim2.new(0.5, -170, 0.5, -180)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = JabarHub
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 6)

-- Judul
local Judul = Instance.new("TextLabel", MainFrame)
Judul.Size = UDim2.new(1,0,0,40)
Judul.Position = UDim2.new(0,0,0,10)
Judul.BackgroundTransparency = 1
Judul.Text = "Jabar Hub • Otomatis Marshmallow"
Judul.TextColor3 = Color3.new(1,1,1)
Judul.TextSize = 18
Judul.Font = Enum.Font.SourceSansBold

-- Jumlah Marshmallow
local JumlahMS = Instance.new("TextLabel", MainFrame)
JumlahMS.Size = UDim2.new(1,0,0,30)
JumlahMS.Position = UDim2.new(0,0,0,45)
JumlahMS.BackgroundTransparency = 1
JumlahMS.Text = "Jumlah MS: 0"
JumlahMS.TextColor3 = Color3.fromRGB(255,245,120)
JumlahMS.TextSize = 18
JumlahMS.Font = Enum.Font.SourceSansBold

-- Status Proses
local Status = Instance.new("TextLabel", MainFrame)
Status.Size = UDim2.new(1,-20,0,22)
Status.Position = UDim2.new(0,15,0,75)
Status.BackgroundTransparency = 1
Status.Text = "Status: Menunggu"
Status.TextColor3 = Color3.fromRGB(180,180,180)
Status.TextSize = 13
Status.Font = Enum.Font.SourceSansItalic
Status.TextXAlignment = Enum.TextXAlignment.Left

-- Jenis Marshmallow
local BagianStat = Instance.new("Frame", MainFrame)
BagianStat.Size = UDim2.new(1,-30,0,80)
BagianStat.Position = UDim2.new(0,15,0,100)
BagianStat.BackgroundTransparency = 1

local function TeksHijau(isi, posisi)
    local teks = Instance.new("TextLabel", BagianStat)
    teks.Size = UDim2.new(1,0,0,18)
    teks.Position = posisi
    teks.BackgroundTransparency = 1
    teks.Text = isi
    teks.TextColor3 = Color3.fromRGB(140,220,130)
    teks.TextSize = 15
    teks.Font = Enum.Font.SourceSans
    teks.TextXAlignment = Enum.TextXAlignment.Left
    return teks
end

local Kecil = TeksHijau("Kecil: 0", UDim2.new(0,0,0,0))
local Sedang = TeksHijau("Sedang: 0", UDim2.new(0,0,0,18))
local Besar = TeksHijau("Besar: 0", UDim2.new(0,0,0,36))

-- Bahan-Bahan
local BagianBahan = Instance.new("Frame", MainFrame)
BagianBahan.Size = UDim2.new(1,-30,0,60)
BagianBahan.Position = UDim2.new(0,15,0,190)
BagianBahan.BackgroundTransparency = 1

local function TeksUngu(isi, posisi)
    local teks = Instance.new("TextLabel", BagianBahan)
    teks.Size = UDim2.new(1,0,0,18)
    teks.Position = posisi
    teks.BackgroundTransparency = 1
    teks.Text = isi
    teks.TextColor3 = Color3.fromRGB(170,170,230)
    teks.TextSize = 15
    teks.Font = Enum.Font.SourceSans
    teks.TextXAlignment = Enum.TextXAlignment.Left
    return teks
end

local Air = TeksUngu("Air: 0", UDim2.new(0,0,0,0))
local Gula = TeksUngu("Kantong Gula: 0", UDim2.new(0,0,0,18))
local Gelatin = TeksUngu("Gelatin: 0", UDim2.new(0,0,0,36))

-- Tombol Mulai/Hentikan
local TombolMulai = Instance.new("TextButton", MainFrame)
TombolMulai.Size = UDim2.new(1,-20,0,50)
TombolMulai.Position = UDim2.new(0,10,1,-60)
TombolMulai.BackgroundColor3 = Color3.fromRGB(0,170,10)
TombolMulai.Text = "Mulai Otomatis"
TombolMulai.TextColor3 = Color3.new(1,1,1)
TombolMulai.TextSize = 22
TombolMulai.Font = Enum.Font.SourceSansBold
TombolMulai.AutoButtonColor = false
Instance.new("UICorner", TombolMulai).CornerRadius = UDim.new(0,12)

-- ==============================================
-- SISTEM KERJA
-- ==============================================
local Aktif = false
local PemainLokal = Players.LocalPlayer

-- Ambil karakter pemain
local function AmbilKarakter()
    return PemainLokal.Character or PemainLokal.CharacterAdded:Wait()
end

-- Ambil/Pegang barang dari tas
local function PegangBarang(namaBarang)
    local karakter = AmbilKarakter()
    local tubuh = karakter:FindFirstChildOfClass("Humanoid")
    if not tubuh or tubuh.Health <= 0 then return false end
    local tas = PemainLokal:FindFirstChild("Backpack")
    if not tas then return false end
    if karakter:FindFirstChild(namaBarang) then return true end
    local barang = tas:FindFirstChild(namaBarang)
    if not barang then return false end
    tubuh:EquipTool(barang)
    task.wait(0.35)
    return true
end

-- ✅ Fungsi Otomatis Tekan Tombol E
local function TekanE()
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    task.wait(0.1)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    task.wait(0.3)
end

-- Jalankan perintah pada kompor/alat masak
local function GunakanKompor(kataKunci)
    local karakter = AmbilKarakter()
    local posisi = karakter:FindFirstChild("HumanoidRootPart")
    if not posisi then return false end
    local perintahTerbaik, jarakTerbaik = nil, math.huge
    kataKunci = kataKunci:lower()

    for _, benda in ipairs(Workspace:GetDescendants()) do
        if benda:IsA("ProximityPrompt") and benda.Enabled then
            let induk = benda.Parent
            let posInduk = induk:IsA("BasePart") and induk.Position
                or induk:FindFirstChild("HumanoidRootPart") and induk.HumanoidRootPart.Position
                or induk:IsA("Model") and induk:GetPivot().Position
            if posInduk then
                let jarak = (posisi.Position - posInduk).Magnitude
                if jarak < benda.MaxActivationDistance and jarak < jarakTerbaik and induk.Name:lower():find(kataKunci) then
                    perintahTerbaik = benda
                    jarakTerbaik = jarak
                end
            end
        end
    end

    if perintahTerbaik then
        if type(fireproximityprompt) == "function" then
            fireproximityprompt(perintahTerbaik)
        else
            perintahTerbaik:InputHoldBegin()
            TekanE() -- Langsung tekan E
            task.wait(perintahTerbaik.HoldDuration + 0.15)
            perintahTerbaik:InputHoldEnd()
        end
        task.wait(0.4)
        return true
    end
    return false
end

-- Cek jumlah barang secara otomatis
task.spawn(function()
    while task.wait(0.5) do
        if not JabarHub:IsDescendantOf(CoreGui) then break end
        let a, g, ge, k, s, b = 0,0,0,0,0,0
        local function CekBarang(induk)
            if not induk then return end
            for _, barang in ipairs(induk:GetChildren()) do
                if barang:IsA("Tool") then
                    let nama = barang.Name
                    if nama == "Water" then a +=1
                    elseif nama == "Sugar Block Bag" then g +=1
                    elseif nama == "Gelatin" then ge +=1
                    elseif nama:lower():find("small marshmallow") then k +=1
                    elseif nama:lower():find("medium marshmallow") then s +=1
                    elseif nama:lower():find("large marshmallow") then b +=1
                    end
                end
            end
        end
        CekBarang(PemainLokal:FindFirstChild("Backpack"))
        CekBarang(AmbilKarakter())
        Kecil.Text = "Kecil: "..k
        Sedang.Text = "Sedang: "..s
        Besar.Text = "Besar: "..b
        JumlahMS.Text = "Jumlah MS: "..(k+s+b)
        Air.Text = "Air: "..a
        Gula.Text = "Kantong Gula: "..g
        Gelatin.Text = "Gelatin: "..ge
    end
end)

-- Proses Utama Membuat Marshmallow
task.spawn(function()
    while task.wait(0.6) do
        if not Aktif then
            Status.Text = "Status: Menunggu"
            continue
        end
        let tubuh = AmbilKarakter():FindFirstChildOfClass("Humanoid")
        if not tubuh or tubuh.Health <= 0 then
            Status.Text = "Status: Menunggu karakter..."
            task.wait(2)
            continue
        end

        -- Langkah 1: Masukkan Air
        Status.Text = "Memasukkan Air..."
        if not PegangBarang("Water") then Status.Text = "Air habis/tidak ada!"; task.wait(2); continue end
        TekanE() -- Langsung tekan E setelah pegang
        if not GunakanKompor("stove") and not GunakanKompor("cook") then Status.Text = "Kompor tidak ditemukan!"; task.wait(2); continue end
        for detik = 30,1,-1 do if not Aktif then break end; Status.Text = "Memanaskan: "..detik.." dtk"; task.wait(1) end

        -- Langkah 2: Masukkan Gula
        if not Aktif then continue end
        Status.Text = "Memasukkan Gula..."
        if not PegangBarang("Sugar Block Bag") then Status.Text = "Gula habis!"; task.wait(2); continue end
        TekanE() -- Langsung tekan E
        GunakanKompor("stove")
        task.wait(1.8)

        -- Langkah 3: Masukkan Gelatin
        if not Aktif then continue end
        Status.Text = "Memasukkan Gelatin..."
        if not PegangBarang("Gelatin") then Status.Text = "Gelatin habis!"; task.wait(2); continue end
        TekanE() -- Langsung tekan E
        GunakanKompor("stove")
        task.wait(1.8)

        -- Langkah 4: Tunggu sampai matang
        if not Aktif then continue end
        for detik = 45,1,-1 do if not Aktif then break end; Status.Text = "Mengental: "..detik.." dtk"; task.wait(1) end

        -- Langkah 5: Ambil hasil jadi
        if not Aktif then continue end
        Status.Text = "Mengambil Marshmallow..."
        if PegangBarang("Empty Bag") or PegangBarang("Bag") then
            TekanE() -- Langsung tekan E
            GunakanKompor("stove")
            task.wait(2.2)
        else
            Status.Text = "Kantong kosong tidak ada!"
            task.wait(2)
        end
    end
end)

-- Tombol untuk Menjalankan/Menghentikan
TombolMulai.MouseButton1Click:Connect(function()
    Aktif = not Aktif
    TombolMulai.BackgroundColor3 = Aktif and Color3.fromRGB(170,0,10) or Color3.fromRGB(0,170,10)
    TombolMulai.Text = Aktif and "Hentikan" or "Mulai Otomatis"
end)

-- Sembunyikan/Tampilkan Tampilan dengan tombol K
UserInputService.InputBegan:Connect(function(input, diproses)
    if diproses then return end
    if input.KeyCode == Enum.KeyCode.K then
        MainFrame.Visible = not MainFrame.Visible
    end
end)
