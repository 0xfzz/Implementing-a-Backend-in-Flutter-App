# Appwrite Collection Setup Script
# This script creates all necessary collections with proper relationships for the Kede Grocery App

# Configuration
$ENDPOINT = "https://nyc.cloud.appwrite.io/v1"
$PROJECT_ID = "x"
$DATABASE_ID = "x"
$API_KEY = "x"  # Replace with your Appwrite API key

# Headers for API requests
$headers = @{
    "Content-Type"       = "application/json"
    "X-Appwrite-Project" = $PROJECT_ID
    "X-Appwrite-Key"     = $API_KEY
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Appwrite Collection Setup Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Function to create a collection
function Create-Collection {
    param(
        [string]$collectionId,
        [string]$name,
        [string]$permissionsJson = "[]"
    )
    
    Write-Host "Creating collection: $name ($collectionId)..." -ForegroundColor Yellow
    
    $body = @"
{
    "collectionId": "$collectionId",
    "name": "$name",
    "permissions": $permissionsJson,
    "documentSecurity": true
}
"@
    
    try {
        $response = Invoke-RestMethod -Uri "$ENDPOINT/databases/$DATABASE_ID/collections" `
            -Method Post -Headers $headers -Body $body
        Write-Host "✓ Collection created successfully" -ForegroundColor Green
        return $response
    }
    catch {
        Write-Host "✗ Error: $_" -ForegroundColor Red
        return $null
    }
}

# Function to create an attribute
function Create-Attribute {
    param(
        [string]$collectionId,
        [string]$key,
        [string]$type,
        [bool]$required = $false,
        [object]$default = $null,
        [int]$size = 255,
        [object]$array = $false
    )
    
    Write-Host "  Adding attribute: $key ($type)..." -ForegroundColor Gray
    
    $endpoint = "$ENDPOINT/databases/$DATABASE_ID/collections/$collectionId/attributes/$type"
    
    $body = @{
        key      = $key
        required = $required
        array    = $array
    }
    
    if ($type -eq "string") {
        $body.size = $size
    }
    
    if ($default -ne $null) {
        $body.default = $default
    }
    
    $jsonBody = $body | ConvertTo-Json
    
    try {
        Invoke-RestMethod -Uri $endpoint -Method Post -Headers $headers -Body $jsonBody | Out-Null
        Write-Host "  ✓ Attribute added" -ForegroundColor Green
    }
    catch {
        Write-Host "  ✗ Error: $_" -ForegroundColor Red
    }
    
    Start-Sleep -Milliseconds 500
}

# Function to create a relationship attribute
function Create-Relationship {
    param(
        [string]$collectionId,
        [string]$key,
        [string]$relatedCollectionId,
        [string]$type = "oneToMany",
        [bool]$twoWay = $true,
        [string]$twoWayKey = "",
        [string]$onDelete = "cascade"
    )
    
    Write-Host "  Adding relationship: $key -> $relatedCollectionId ($type)..." -ForegroundColor Magenta
    
    $endpoint = "$ENDPOINT/databases/$DATABASE_ID/collections/$collectionId/attributes/relationship"
    
    $body = @{
        relatedCollectionId = $relatedCollectionId
        type                = $type
        twoWay              = $twoWay
        key                 = $key
        onDelete            = $onDelete
    }
    
    if ($twoWay -and $twoWayKey -ne "") {
        $body.twoWayKey = $twoWayKey
    }
    
    $jsonBody = $body | ConvertTo-Json
    
    try {
        Invoke-RestMethod -Uri $endpoint -Method Post -Headers $headers -Body $jsonBody | Out-Null
        Write-Host "  ✓ Relationship added" -ForegroundColor Green
    }
    catch {
        Write-Host "  ✗ Error: $_" -ForegroundColor Red
    }
    
    Start-Sleep -Milliseconds 500
}

Write-Host "Step 1: Creating Categories Collection" -ForegroundColor Cyan
Write-Host "----------------------------------------" -ForegroundColor Cyan
Create-Collection -collectionId "categories" -name "Categories"
Create-Attribute -collectionId "categories" -key "name" -type "string" -required $true -size 100
Create-Attribute -collectionId "categories" -key "slug" -type "string" -required $true -size 100
Create-Attribute -collectionId "categories" -key "icon" -type "string" -required $false -size 50
Create-Attribute -collectionId "categories" -key "description" -type "string" -required $false -size 500
Create-Attribute -collectionId "categories" -key "imageUrl" -type "string" -required $false -size 500
Create-Attribute -collectionId "categories" -key "itemCount" -type "integer" -required $false -default 0
Write-Host ""

Write-Host "Step 2: Creating Products Collection" -ForegroundColor Cyan
Write-Host "----------------------------------------" -ForegroundColor Cyan
Create-Collection -collectionId "products" -name "Products"
Create-Attribute -collectionId "products" -key "name" -type "string" -required $true -size 200
Create-Attribute -collectionId "products" -key "slug" -type "string" -required $true -size 200
Create-Attribute -collectionId "products" -key "description" -type "string" -required $true -size 2000
Create-Attribute -collectionId "products" -key "price" -type "float" -required $true
Create-Attribute -collectionId "products" -key "stock" -type "integer" -required $false -default 0
Create-Attribute -collectionId "products" -key "unit" -type "string" -required $false -size 20 -default "kg"
Create-Attribute -collectionId "products" -key "sku" -type "string" -required $false -size 50
Create-Attribute -collectionId "products" -key "isAvailable" -type "boolean" -required $false -default $true
Create-Attribute -collectionId "products" -key "isFeatured" -type "boolean" -required $false -default $false
Create-Attribute -collectionId "products" -key "averageRating" -type "float" -required $false
Create-Attribute -collectionId "products" -key "reviewCount" -type "integer" -required $false -default 0
Create-Attribute -collectionId "products" -key "imageUrls" -type "string" -required $false -size 500 -array $true
Create-Relationship -collectionId "products" -key "category" -relatedCollectionId "categories" -type "manyToOne" -twoWay $true -twoWayKey "products" -onDelete "setNull"
Write-Host ""

Write-Host "Step 3: Creating Cart Collection" -ForegroundColor Cyan
Write-Host "----------------------------------------" -ForegroundColor Cyan
Create-Collection -collectionId "carts" -name "Carts" -permissionsJson '["read(\"users\")", "write(\"users\")"]'
Create-Attribute -collectionId "carts" -key "userId" -type "string" -required $true -size 100
Create-Attribute -collectionId "carts" -key "quantity" -type "integer" -required $true
Create-Attribute -collectionId "carts" -key "price" -type "float" -required $true
Create-Relationship -collectionId "carts" -key "product" -relatedCollectionId "products" -type "manyToOne" -twoWay $false -onDelete "cascade"
Write-Host ""

Write-Host "Step 4: Creating Orders Collection" -ForegroundColor Cyan
Write-Host "----------------------------------------" -ForegroundColor Cyan
Create-Collection -collectionId "orders" -name "Orders" -permissionsJson '["read(\"users\")", "write(\"users\")"]'
Create-Attribute -collectionId "orders" -key "userId" -type "string" -required $true -size 100
Create-Attribute -collectionId "orders" -key "orderNumber" -type "string" -required $true -size 50
Create-Attribute -collectionId "orders" -key "status" -type "string" -required $true -size 50
Create-Attribute -collectionId "orders" -key "paymentMethod" -type "string" -required $true -size 50
Create-Attribute -collectionId "orders" -key "paymentStatus" -type "string" -required $true -size 50
Create-Attribute -collectionId "orders" -key "subtotal" -type "float" -required $true
Create-Attribute -collectionId "orders" -key "shippingCost" -type "float" -required $false -default 0
Create-Attribute -collectionId "orders" -key "tax" -type "float" -required $false -default 0
Create-Attribute -collectionId "orders" -key "discount" -type "float" -required $false -default 0
Create-Attribute -collectionId "orders" -key "total" -type "float" -required $true
Create-Attribute -collectionId "orders" -key "shippingAddress" -type "string" -required $true -size 500
Create-Attribute -collectionId "orders" -key "notes" -type "string" -required $false -size 1000
Create-Attribute -collectionId "orders" -key "items" -type "string" -required $false -size 10000
Write-Host ""

Write-Host "Step 5: Creating Wishlist Collection" -ForegroundColor Cyan
Write-Host "----------------------------------------" -ForegroundColor Cyan
Create-Collection -collectionId "wishlists" -name "Wishlists" -permissionsJson '["read(\"users\")", "write(\"users\")"]'
Create-Attribute -collectionId "wishlists" -key "userId" -type "string" -required $true -size 100
Create-Relationship -collectionId "wishlists" -key "product" -relatedCollectionId "products" -type "manyToOne" -twoWay $false -onDelete "cascade"
Write-Host ""

Write-Host "Step 6: Creating Reviews Collection" -ForegroundColor Cyan
Write-Host "----------------------------------------" -ForegroundColor Cyan
Create-Collection -collectionId "reviews" -name "Reviews" -permissionsJson '["read(\"any\")", "write(\"users\")"]'
Create-Attribute -collectionId "reviews" -key "userId" -type "string" -required $true -size 100
Create-Attribute -collectionId "reviews" -key "userName" -type "string" -required $true -size 200
Create-Attribute -collectionId "reviews" -key "userAvatar" -type "string" -required $false -size 500
Create-Attribute -collectionId "reviews" -key "rating" -type "float" -required $true
Create-Attribute -collectionId "reviews" -key "title" -type "string" -required $false -size 200
Create-Attribute -collectionId "reviews" -key "comment" -type "string" -required $true -size 2000
Create-Attribute -collectionId "reviews" -key "isVerified" -type "boolean" -required $false -default $false
Create-Relationship -collectionId "reviews" -key "product" -relatedCollectionId "products" -type "manyToOne" -twoWay $true -twoWayKey "reviews" -onDelete "cascade"
Write-Host ""

Write-Host "Step 7: Creating Notifications Collection" -ForegroundColor Cyan
Write-Host "----------------------------------------" -ForegroundColor Cyan
Create-Collection -collectionId "notifications" -name "Notifications" -permissionsJson '["read(\"users\")", "write(\"users\")"]'
Create-Attribute -collectionId "notifications" -key "userId" -type "string" -required $true -size 100
Create-Attribute -collectionId "notifications" -key "type" -type "string" -required $true -size 50
Create-Attribute -collectionId "notifications" -key "title" -type "string" -required $true -size 200
Create-Attribute -collectionId "notifications" -key "message" -type "string" -required $true -size 1000
Create-Attribute -collectionId "notifications" -key "isRead" -type "boolean" -required $false -default $false
Create-Attribute -collectionId "notifications" -key "hasGreenDot" -type "boolean" -required $false -default $false
Create-Attribute -collectionId "notifications" -key "actionUrl" -type "string" -required $false -size 500
Write-Host ""

Write-Host "Step 8: Creating Addresses Collection" -ForegroundColor Cyan
Write-Host "----------------------------------------" -ForegroundColor Cyan
Create-Collection -collectionId "addresses" -name "Addresses" -permissionsJson '["read(\"users\")", "write(\"users\")"]'
Create-Attribute -collectionId "addresses" -key "userId" -type "string" -required $true -size 100
Create-Attribute -collectionId "addresses" -key "fullName" -type "string" -required $true -size 200
Create-Attribute -collectionId "addresses" -key "phoneNumber" -type "string" -required $true -size 20
Create-Attribute -collectionId "addresses" -key "email" -type "string" -required $false -size 200
Create-Attribute -collectionId "addresses" -key "street" -type "string" -required $true -size 500
Create-Attribute -collectionId "addresses" -key "city" -type "string" -required $true -size 100
Create-Attribute -collectionId "addresses" -key "state" -type "string" -required $false -size 100
Create-Attribute -collectionId "addresses" -key "zipCode" -type "string" -required $true -size 20
Create-Attribute -collectionId "addresses" -key "country" -type "string" -required $false -size 100 -default "USA"
Create-Attribute -collectionId "addresses" -key "isDefault" -type "boolean" -required $false -default $false
Create-Attribute -collectionId "addresses" -key "type" -type "string" -required $false -size 50 -default "SHIPPING"
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Collection setup complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Ask if user wants to seed data
Write-Host "Do you want to seed the database with sample data? (Y/N): " -ForegroundColor Yellow -NoNewline
$seedChoice = Read-Host

if ($seedChoice -eq 'Y' -or $seedChoice -eq 'y') {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Seeding Database with Sample Data" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    # Wait for collections to be fully ready
    Write-Host "Waiting for collections to be ready..." -ForegroundColor Gray
    Start-Sleep -Seconds 3
    
    # Function to create a document
    function Create-Document {
        param(
            [string]$collectionId,
            [string]$documentId,
            [hashtable]$data
        )
        
        $endpoint = "$ENDPOINT/databases/$DATABASE_ID/collections/$collectionId/documents"
        
        $body = @{
            documentId = $documentId
            data       = $data
        } | ConvertTo-Json -Depth 10
        
        try {
            Invoke-RestMethod -Uri $endpoint -Method Post -Headers $headers -Body $body | Out-Null
            Write-Host "  ✓ Created: $documentId" -ForegroundColor Green
            return $true
        }
        catch {
            Write-Host "  ✗ Error: $documentId - $_" -ForegroundColor Red
            return $false
        }
        
        Start-Sleep -Milliseconds 200
    }
    
    Write-Host "Step 1: Seeding Categories..." -ForegroundColor Cyan
    Write-Host "----------------------------------------" -ForegroundColor Cyan
    
    $categories = @(
        @{ id = "cat_fruits"; name = "Fruits"; slug = "fruits"; icon = "🍎"; description = "Fresh fruits and berries"; itemCount = 0 }
        @{ id = "cat_vegetables"; name = "Vegetables"; slug = "vegetables"; icon = "🥕"; description = "Fresh vegetables"; itemCount = 0 }
        @{ id = "cat_dairy"; name = "Dairy"; slug = "dairy"; icon = "🥛"; description = "Milk, cheese, and dairy products"; itemCount = 0 }
        @{ id = "cat_meat"; name = "Meat & Seafood"; slug = "meat"; icon = "🥩"; description = "Fresh meat, poultry and seafood"; itemCount = 0 }
        @{ id = "cat_bakery"; name = "Bakery"; slug = "bakery"; icon = "🥖"; description = "Fresh bread and pastries"; itemCount = 0 }
    )
    
    foreach ($cat in $categories) {
        Create-Document -collectionId "categories" -documentId $cat.id -data @{
            name        = $cat.name
            slug        = $cat.slug
            icon        = $cat.icon
            description = $cat.description
            itemCount   = $cat.itemCount
        }
    }
    Write-Host ""
    
    Write-Host "Step 2: Seeding Products..." -ForegroundColor Cyan
    Write-Host "----------------------------------------" -ForegroundColor Cyan
    
    # Wait for categories to be ready for relationships
    Start-Sleep -Seconds 2
    
    $products = @(
        @{ 
            id = "prod_apple"; name = "Fresh Red Apple"; slug = "fresh-red-apple"
            description = "Crispy and sweet red apples from local orchards. Perfect for snacking, baking, or making fresh juice."
            price = 3.99; stock = 150; unit = "kg"; categoryId = "cat_fruits"
            imageUrls = @("https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&h=400&fit=crop")
            isFeatured = $true; isAvailable = $true
        }
        @{ 
            id = "prod_banana"; name = "Organic Banana"; slug = "organic-banana"
            description = "Fresh yellow bananas, rich in potassium. Perfect for smoothies, baking, or eating on the go."
            price = 2.49; stock = 200; unit = "kg"; categoryId = "cat_fruits"
            imageUrls = @("https://images.unsplash.com/photo-1603833665858-e61d17a86224?w=400&h=400&fit=crop")
            isFeatured = $true; isAvailable = $true
        }
        @{ 
            id = "prod_orange"; name = "Valencia Orange"; slug = "valencia-orange"
            description = "Juicy Valencia oranges packed with vitamin C. Sweet and refreshing."
            price = 4.29; stock = 120; unit = "kg"; categoryId = "cat_fruits"
            imageUrls = @("https://images.unsplash.com/photo-1582979512210-99b6a53386f9?w=400&h=400&fit=crop")
            isFeatured = $false; isAvailable = $true
        }
        @{ 
            id = "prod_strawberry"; name = "Sweet Strawberry"; slug = "sweet-strawberry"
            description = "Premium sweet strawberries. Great for desserts, smoothies, or eating fresh."
            price = 6.99; stock = 80; unit = "kg"; categoryId = "cat_fruits"
            imageUrls = @("https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=400&h=400&fit=crop")
            isFeatured = $true; isAvailable = $true
        }
        @{ 
            id = "prod_watermelon"; name = "Seedless Watermelon"; slug = "seedless-watermelon"
            description = "Sweet seedless watermelon. Perfect for hot summer days."
            price = 3.49; stock = 60; unit = "kg"; categoryId = "cat_fruits"
            imageUrls = @("https://images.unsplash.com/photo-1589984662646-e7b2e4962755?w=400&h=400&fit=crop")
            isFeatured = $false; isAvailable = $true
        }
        @{ 
            id = "prod_carrot"; name = "Organic Carrot"; slug = "organic-carrot"
            description = "Fresh organic carrots. Crunchy and sweet, perfect for salads or snacking."
            price = 2.99; stock = 180; unit = "kg"; categoryId = "cat_vegetables"
            imageUrls = @("https://images.unsplash.com/photo-1598170845058-32b9d6a5da37?w=400&h=400&fit=crop")
            isFeatured = $false; isAvailable = $true
        }
        @{ 
            id = "prod_tomato"; name = "Vine Tomato"; slug = "vine-tomato"
            description = "Ripe vine tomatoes bursting with flavor. Perfect for salads and sauces."
            price = 3.49; stock = 140; unit = "kg"; categoryId = "cat_vegetables"
            imageUrls = @("https://images.unsplash.com/photo-1592841200221-a6898f307baa?w=400&h=400&fit=crop")
            isFeatured = $true; isAvailable = $true
        }
        @{ 
            id = "prod_broccoli"; name = "Fresh Broccoli"; slug = "fresh-broccoli"
            description = "Fresh green broccoli crowns. Rich in vitamins and minerals."
            price = 4.49; stock = 90; unit = "kg"; categoryId = "cat_vegetables"
            imageUrls = @("https://images.unsplash.com/photo-1628773822990-202ced7c3743?w=400&h=400&fit=crop")
            isFeatured = $false; isAvailable = $true
        }
        @{ 
            id = "prod_milk"; name = "Fresh Whole Milk"; slug = "fresh-whole-milk"
            description = "100% pure fresh whole milk. Pasteurized for safety while maintaining natural flavor."
            price = 3.99; stock = 250; unit = "liter"; categoryId = "cat_dairy"
            imageUrls = @("https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400&h=400&fit=crop")
            isFeatured = $true; isAvailable = $true
        }
        @{ 
            id = "prod_cheese"; name = "Aged Cheddar Cheese"; slug = "aged-cheddar-cheese"
            description = "Premium aged cheddar cheese with rich, sharp flavor."
            price = 8.99; stock = 60; unit = "kg"; categoryId = "cat_dairy"
            imageUrls = @("https://images.unsplash.com/photo-1618164436241-4473940d1f5c?w=400&h=400&fit=crop")
            isFeatured = $false; isAvailable = $true
        }
        @{ 
            id = "prod_bread"; name = "Whole Wheat Bread"; slug = "whole-wheat-bread"
            description = "Freshly baked whole wheat bread. Soft and nutritious."
            price = 2.99; stock = 120; unit = "piece"; categoryId = "cat_bakery"
            imageUrls = @("https://images.unsplash.com/photo-1585478259715-876acc5be8eb?w=400&h=400&fit=crop")
            isFeatured = $false; isAvailable = $true
        }
        @{ 
            id = "prod_chicken"; name = "Fresh Chicken Breast"; slug = "fresh-chicken-breast"
            description = "Premium boneless chicken breast. Lean protein, perfect for grilling."
            price = 9.99; stock = 100; unit = "kg"; categoryId = "cat_meat"
            imageUrls = @("https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=400&h=400&fit=crop")
            isFeatured = $true; isAvailable = $true
        }
    )
    
    foreach ($prod in $products) {
        Create-Document -collectionId "products" -documentId $prod.id -data @{
            name        = $prod.name
            slug        = $prod.slug
            description = $prod.description
            price       = $prod.price
            stock       = $prod.stock
            unit        = $prod.unit
            category    = $prod.categoryId
            imageUrls   = $prod.imageUrls
            isFeatured  = $prod.isFeatured
            isAvailable = $prod.isAvailable
            reviewCount = 0
        }
    }
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Seeding Complete!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Sample data created:" -ForegroundColor Yellow
    Write-Host "  - 5 Categories" -ForegroundColor White
    Write-Host "  - 12 Products with images" -ForegroundColor White
    Write-Host ""
}

Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Update AppwriteConstants with collection IDs: 'categories', 'products', 'carts', etc." -ForegroundColor White
Write-Host "2. Create indexes for frequently queried fields (userId, slug)" -ForegroundColor White
Write-Host "3. Set up collection-level permissions in Appwrite Console" -ForegroundColor White
Write-Host "4. Test your Flutter app!" -ForegroundColor White
Write-Host ""
