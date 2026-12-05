# Dùng hàm SQL, HTTP và token của Run-FinalSmoke trên đúng StoreDev.
function Send-StoreForm($client, $path, $page, $fields) {
    $fields['__RequestVerificationToken'] = Read-Token (Invoke-Request $client GET $page)
    Invoke-Request $client POST $path $fields
}

function New-CheckoutRequest($client, $address, $key) {
    $token = Read-Token (Invoke-Request $client GET '/Store/Checkout')
    $body = 'addressId='+$address+'&requestKey='+$key+'&__RequestVerificationToken='+[Uri]::EscapeDataString($token)
    $content = [Net.Http.StringContent]::new($body,[Text.Encoding]::UTF8,'application/x-www-form-urlencoded')
    [pscustomobject]@{Client=$client;Content=$content}
}

function Test-StoreSales {
    if ((Sql 'SELECT DB_NAME()') -ne 'MedicalEquipmentDB_StoreDev') { throw 'Dừng trước khi ghi fixture bán hàng.' }
    $baseline = @(Read-DatabaseBaseline)
    $admin = $clients['ADMIN']; $manager = $clients['MANAGER']; $staff = $clients['STAFF']
    $staffId = Sql 'SELECT UserId FROM dbo.Users WHERE Username=@u' @{u=$prefix+'_STAFF'}
    $emailA=$prefix+'a@example.invalid'; $emailB=$prefix+'b@example.invalid'
    $skuA=$prefix+'-A'; $skuB=$prefix+'-B'
    $buyers=@(); $addresses=@()
    try {
        foreach ($email in @($emailA,$emailB)) {
            $handler = [Net.Http.HttpClientHandler]::new()
            $handler.AllowAutoRedirect=$false; $handler.UseProxy=$false
            $buyer=[Net.Http.HttpClient]::new($handler)
            $buyers+= $buyer
            Assert-Equal 'M5 đăng ký khách' (Post-Form $buyer '/Store/Register' @{FullName='Khách QA';Email=$email;NewPassword=$secret;Confirmation=$secret}).Status 302
            Assert-Equal 'M5 đăng nhập khách' (Post-Form $buyer '/Store/Login' @{Email=$email;Password=$secret}).Path '/Store/Profile'
            Assert-Equal 'M5 địa chỉ giao hàng' (Send-StoreForm $buyer '/Store/SaveAddress' '/Store/Profile' @{Recipient='Người nhận QA';Phone='0900000000';Street='Địa chỉ thử nghiệm'}).Status 302
            $addresses+=Sql 'SELECT a.AddressId FROM dbo.CustomerAddresses a JOIN dbo.Customers c ON c.CustomerId=a.CustomerId WHERE c.Email=@e' @{e=$email}
        }
        $a=$buyers[0];$b=$buyers[1]
        if ($env:MEDICAL_QA_DEMO_CART -eq '1') {
            # Chỉ dùng giỏ của khách fixture, đọc các SKU trình diễn từ StoreDev.
            $demoId = Sql "SELECT ProductId FROM dbo.StoreProducts WHERE Sku=N'DEMO-CD02'"
            Assert-Equal 'Demo thêm ống nghe vào giỏ khách QA' (Send-StoreForm $a '/Store/UpdateCart' '/Store/Profile' @{id=$demoId;quantity=1;command='add'}).Status 302
            Assert-Equal 'Demo giỏ SQL chứa đúng một ống nghe' (Sql 'SELECT i.Quantity FROM dbo.CartItems i JOIN dbo.Customers c ON c.CustomerId=i.CustomerId WHERE c.Email=@e AND i.ProductId=@id' @{e=$emailA;id=$demoId}) 1
            Assert-Equal 'Demo bỏ ống nghe khỏi giỏ fixture' (Send-StoreForm $a '/Store/UpdateCart' '/Store/Cart' @{id=$demoId;quantity=1;command='remove'}).Status 302
            foreach ($sku in @('DEMO-PB04','DEMO-CD05')) {
                $demoId = Sql 'SELECT ProductId FROM dbo.StoreProducts WHERE Sku=@s' @{s=$sku}
                Assert-Equal "Demo máy chủ từ chối mua trực tiếp $sku" (Send-StoreForm $a '/Store/UpdateCart' '/Store/Profile' @{id=$demoId;quantity=1;command='add'}).Status 409
            }
        }
        Assert-Equal 'M5 sửa họ tên của khách' (Send-StoreForm $a '/Store/SaveProfile' '/Store/Profile' @{fullName='Hồ sơ thử nghiệm'}).Status 302
        Assert-Equal 'M5 họ tên mới lưu trong SQL' (Sql 'SELECT FullName FROM dbo.Customers WHERE Email=@e' @{e=$emailA}) 'Hồ sơ thử nghiệm'
        Assert-Equal 'M5 khách không vào quản trị bán hàng' (Invoke-Request $a GET '/Store/Sales').Path '/Account/Login'
        Assert-Equal 'M5 STAFF thiếu quyền' (Invoke-Request $staff GET '/Store/Sales').Status 403
        Assert-Equal 'M5 ENGINEER bị từ chối' ((Invoke-Request $clients['ENGINEER'] GET '/Store/Sales').Path -like '*AccessDenied*') $true
        Assert-Equal 'M5 ADMIN và MANAGER thấy dashboard' ((Invoke-Request $admin GET '/Store/Sales').Status -eq 200 -and (Invoke-Request $manager GET '/Store/Sales').Status -eq 200) $true
        $ids=@()
        foreach ($sku in @($skuA,$skuB)) {
            $product=@{Sku=$sku;Name='Thiết bị QA';Category='Danh mục QA';Brand='QA';ImageKey='PRD-01';Price='125000';IsActive='true';adjustment=1}
            Assert-Equal 'M5 tạo SKU và tồn bán' (Post-Form $manager '/Store/EditProduct' $product).Status 302
            $ids+=Sql 'SELECT ProductId FROM dbo.StoreProducts WHERE Sku=@s' @{s=$sku}
        }
        $stockA=$ids[0];$stockB=$ids[1]
        $page='/Store/Product/'+$stockA
        Assert-Equal 'M5 tìm SKU từ SQL' ([regex]::Matches((Invoke-Request $a GET ('/Store/Products?q='+$skuA)).Body,'<article class="med-store-card">').Count) 1
        Assert-Equal 'M5 không nhận POST thiếu CSRF' ((Invoke-Request $a POST '/Store/UpdateCart' @{id=$stockA;quantity=1;command='add'}).Status -ge 400) $true
        Assert-Equal 'M5 chặn số lượng vượt tồn' (Send-StoreForm $a '/Store/UpdateCart' $page @{id=$stockA;quantity=2;command='set'}).Status 409
        foreach($buyer in $buyers) {
            Assert-Equal 'M5 giỏ theo khách' (Send-StoreForm $buyer '/Store/UpdateCart' $page @{id=$stockA;quantity=1;command='set';price=1}).Status 302
        }
        $keyA=[guid]::NewGuid();$keyB=[guid]::NewGuid()
        Assert-Equal 'M5 từ chối địa chỉ khách khác' (Send-StoreForm $a '/Store/Confirm' '/Store/Checkout' @{addressId=$addresses[1];requestKey=$keyA}).Status 409
        $reqA=New-CheckoutRequest $a $addresses[0] $keyA
        $reqB=New-CheckoutRequest $b $addresses[1] $keyB
        try {
            $taskA=$a.PostAsync("http://localhost:$Port/Store/Confirm",$reqA.Content)
            $taskB=$b.PostAsync("http://localhost:$Port/Store/Confirm",$reqB.Content)
            $resA=$taskA.GetAwaiter().GetResult(); $resB=$taskB.GetAwaiter().GetResult()
            $statuses=@([int]$resA.StatusCode,[int]$resB.StatusCode) | Sort-Object
            Assert-Equal 'M5 hai khách tranh sản phẩm cuối' ($statuses -join '/') '302/409'
            if ([int]$resA.StatusCode -eq 302) {$winner=$a;$loser=$b;$key=$keyA;$address=$addresses[0]}
            else {$winner=$b;$loser=$a;$key=$keyB;$address=$addresses[1]}
        } finally {
            $reqA.Content.Dispose();$reqB.Content.Dispose()
            if ($resA) {$resA.Dispose()}; if ($resB) {$resB.Dispose()}
        }
        $order=Sql 'SELECT OrderId FROM dbo.SalesOrders WHERE RequestKey=@k' @{k=$key}
        Assert-Equal 'M5 giá và snapshot từ SQL' (Sql 'SELECT COUNT(*) FROM dbo.SalesOrderItems WHERE OrderId=@id AND Sku=@s AND UnitPrice=125000 AND Quantity=1' @{id=$order;s=$skuA}) 1
        Assert-Equal 'M5 khóa yêu cầu trả đúng đơn cũ' (Send-StoreForm $winner '/Store/Confirm' '/Store/Profile' @{addressId=$address;requestKey=$key;price=1}).Path ("/Store/Order/$order")
        Assert-Equal 'M5 đơn khác chủ bị ẩn' (Invoke-Request $loser GET "/Store/Order/$order").Status 404
        Assert-Equal 'M5 không hủy đơn người khác' (Send-StoreForm $loser "/Store/Cancel/$order" '/Store/Profile' @{}).Status 404
        Assert-Equal 'M5 hủy hợp lệ' (Send-StoreForm $winner "/Store/Cancel/$order" '/Store/Profile' @{}).Status 302
        Assert-Equal 'M5 hủy lần hai bị chặn' (Send-StoreForm $winner "/Store/Cancel/$order" '/Store/Profile' @{}).Status 409
        Assert-Equal 'M5 hoàn giữ đúng một lần' (Sql 'SELECT OnHand-Reserved FROM dbo.SalesInventory WHERE ProductId=@p' @{p=$stockA}) 1
        foreach($id in $ids) { $null=Send-StoreForm $a '/Store/UpdateCart' $page @{id=$id;quantity=1;command='set'} }
        $null=Sql 'UPDATE dbo.SalesInventory SET OnHand=0 WHERE ProductId=@p' @{p=$stockB}
        $failedKey=[guid]::NewGuid()
        Assert-Equal 'M5 thiếu hàng ở dòng thứ hai' (Send-StoreForm $a '/Store/Confirm' '/Store/Profile' @{addressId=$addresses[0];requestKey=$failedKey}).Status 409
        Assert-Equal 'M5 rollback giữ dòng đầu và đơn' (Sql 'SELECT Reserved+(SELECT COUNT(*) FROM dbo.SalesOrders WHERE RequestKey=@k) FROM dbo.SalesInventory WHERE ProductId=@p' @{p=$stockA;k=$failedKey}) 0
        Assert-Equal 'M5 rollback bảo toàn giỏ' (Sql 'SELECT COUNT(*) FROM dbo.CartItems i JOIN dbo.Customers c ON c.CustomerId=i.CustomerId WHERE c.Email=@e' @{e=$emailA}) 2
        $null=Send-StoreForm $a '/Store/UpdateCart' $page @{id=$stockB;quantity=1;command='remove'}
        $newKey=[guid]::NewGuid()
        $null=Send-StoreForm $a '/Store/Confirm' '/Store/Profile' @{addressId=$addresses[0];requestKey=$newKey;Total=1}
        $id=Sql 'SELECT OrderId FROM dbo.SalesOrders WHERE RequestKey=@k' @{k=$newKey}
        Assert-Equal 'M5 số tiền server' (Sql 'SELECT Total FROM dbo.SalesOrders WHERE OrderId=@id' @{id=$id}) 125000
        $manage='/Store/ManageOrder/'+$id
        Assert-Equal 'M5 cấp quyền cho STAFF' (Send-StoreForm $admin '/Store/StaffPermission' '/Store/Sales' @{userId=$staffId;enabled='true'}).Status 302
        Assert-Equal 'M5 STAFF chưa được giao không thể xem' (Invoke-Request $staff GET $manage).Status 404
        foreach($next in @('Confirmed','Assign','Preparing','Shipping','Completed')) {
            $op=if($next -in @('Confirmed','Assign')){$manager}else{$staff}
            Assert-Equal "M5 xử lý $next" (Send-StoreForm $op "/Store/ProcessOrder/$id" $manage @{next=$next;assignTo=$staffId}).Status 302
        }
        Assert-Equal 'M5 giao hàng xuất đúng một lần' (Sql 'SELECT OnHand+Reserved FROM dbo.SalesInventory WHERE ProductId=@p' @{p=$stockA}) 0
        $receipt = Invoke-Request $a GET "/Store/Order/$id"
        Assert-Equal 'M5 khách đọc chi tiết đơn hoàn tất' $receipt.Status 200
        Assert-Equal 'M5 khách nhận thông báo hoàn tất' ([Net.WebUtility]::HtmlDecode($receipt.Body).Contains('Hoàn tất')) $true
        $changedAddress=@{addressId=$addresses[0];Recipient='Địa chỉ mới QA';Phone='0900000001';Street='Nơi nhận mới'}
        Assert-Equal 'M5 chỉ chủ địa chỉ được sửa' (Send-StoreForm $b '/Store/SaveAddress' '/Store/Profile' $changedAddress).Status 404
        Assert-Equal 'M5 cập nhật địa chỉ' (Send-StoreForm $a '/Store/SaveAddress' '/Store/Profile' $changedAddress).Status 302
        Assert-Equal 'M5 đổi địa chỉ giữ nguyên snapshot' (Sql "SELECT COUNT(*) FROM dbo.SalesOrders WHERE OrderId=@id AND Street=N'Địa chỉ thử nghiệm'" @{id=$id}) 1
        $edit=@{Sku=$skuA;Name='Thiết bị QA';Category='Danh mục QA';Brand='QA';ImageKey='PRD-02';Price='250000';IsActive='true';adjustment=0}
        Assert-Equal 'M5 cập nhật SKU và hình' (Post-Form $manager "/Store/EditProduct/$stockA" $edit).Status 302
        Assert-Equal 'M5 đơn giá cũ giữ nguyên sau sửa giá bán' (Sql 'SELECT UnitPrice FROM dbo.SalesOrderItems WHERE OrderId=@id AND ProductId=@p' @{id=$id;p=$stockA}) 125000
        Assert-Equal 'M5 giữ SKU có lịch sử' (Send-StoreForm $admin "/Store/DeleteProduct/$stockA" '/Store/Sales' @{}).Status 409
        $unusedSku=$prefix+'-UNUSED'
        $edit.Sku=$unusedSku
        Assert-Equal 'M5 tạo SKU chưa sử dụng' (Post-Form $admin '/Store/EditProduct' $edit).Status 302
        $unusedId=Sql 'SELECT ProductId FROM dbo.StoreProducts WHERE Sku=@s' @{s=$unusedSku}
        Assert-Equal 'M5 xóa SKU trống' (Send-StoreForm $admin "/Store/DeleteProduct/$unusedId" '/Store/Sales' @{}).Status 302
        Assert-Equal 'M5 xác minh xóa trong SQL' (Sql 'SELECT COUNT(*) FROM dbo.StoreProducts WHERE ProductId=@p' @{p=$unusedId}) 0
        $revenue=Sql "SELECT COALESCE(SUM(Total),0) FROM dbo.SalesOrders WHERE Status='Completed'"
        Assert-Equal 'M5 doanh thu quản trị khớp SQL' ((Invoke-Request $manager GET '/Store/Sales').Body.Contains($revenue.ToString('N0',[Globalization.CultureInfo]::GetCultureInfo('vi-VN')))) $true
        if ($env:MEDICAL_QA_PLAYWRIGHT_PYTHON -and $env:MEDICAL_QA_STORE_SCREENSHOTS) {
            $env:MEDICAL_QA_BROWSER_USER=$emailA; $env:MEDICAL_QA_BROWSER_PASSWORD=$secret
            $env:MEDICAL_QA_SALES_MANAGER=$prefix+'_MANAGER'
            $env:MEDICAL_QA_SALES_ADMIN=$prefix+'_ADMIN'
            $env:MEDICAL_QA_SALES_STAFF=$prefix+'_STAFF'
            $null=Sql 'UPDATE dbo.SalesInventory SET OnHand=2 WHERE ProductId=@p AND Reserved=0' @{p=$stockB}
            & $env:MEDICAL_QA_PLAYWRIGHT_PYTHON (Join-Path $PSScriptRoot 'Verify-Sales.py') $Port $id $stockA $stockB
            if ($LASTEXITCODE) {throw 'FAIL ảnh và bố cục bán hàng.'}
            Assert-Equal 'M5 luồng trình duyệt xuất một sản phẩm' (Sql 'SELECT OnHand-Reserved FROM dbo.SalesInventory WHERE ProductId=@p' @{p=$stockB}) 1
        } else { Write-Output 'NOT RUN M5 luồng mua hàng trên Edge và ảnh responsive.' }
        $null=Sql 'UPDATE dbo.SalesInventory SET OnHand=1 WHERE ProductId=@p' @{p=$stockB}
        foreach($expired in @($true,$false)) {
            Assert-Equal 'M5 gửi yêu cầu báo giá' (Send-StoreForm $a '/Store/RequestQuote' '/Store/Profile' @{id=$stockB;quantity=1}).Status 302
            $quote=Sql 'SELECT MAX(QuoteId) FROM dbo.QuoteRequests WHERE ProductId=@p' @{p=$stockB}
            Assert-Equal 'M5 duyệt giá' (Send-StoreForm $manager "/Store/ApproveQuote/$quote" '/Store/Sales' @{price=99000;days=5}).Status 302
            if($expired){ $null=Sql 'UPDATE dbo.QuoteRequests SET ExpiresUtc=DATEADD(day,-1,SYSUTCDATETIME()) WHERE QuoteId=@q' @{q=$quote} }
            $payload=@{addressId=$addresses[0];requestKey=[guid]::NewGuid();quoteId=$quote}
            $result=Send-StoreForm $a '/Store/Confirm' '/Store/Profile' $payload
            if ($expired) { Assert-Equal 'M5 báo giá hết hạn' $result.Status 409 }
            else {
                Assert-Equal 'M5 khách xác nhận báo giá thành đơn' $result.Status 302
                Assert-Equal 'M5 snapshot giá đã duyệt' (Sql 'SELECT Total FROM dbo.SalesOrders WHERE QuoteId=@q' @{q=$quote}) 99000
                $payload.requestKey=[guid]::NewGuid()
                Assert-Equal 'M5 không chuyển báo giá lần hai' (Send-StoreForm $a '/Store/Confirm' '/Store/Profile' $payload).Status 409
            }
        }
        $newSecret=[guid]::NewGuid().ToString('N')
        $otherHandler=[Net.Http.HttpClientHandler]::new()
        $otherHandler.AllowAutoRedirect=$false; $otherHandler.UseProxy=$false
        $secondSession=[Net.Http.HttpClient]::new($otherHandler)
        $buyers+=$secondSession
        Assert-Equal 'M5 phiên đăng nhập độc lập' (Post-Form $secondSession '/Store/Login' @{Email=$emailA;Password=$secret}).Path '/Store/Profile'
        Assert-Equal 'M5 đổi mật khẩu' (Send-StoreForm $a '/Store/ChangePassword' '/Store/Profile' @{CurrentPassword=$secret;NewPassword=$newSecret;Confirmation=$newSecret}).Status 302
        Assert-Equal 'M5 phiên cũ hết hiệu lực' (Invoke-Request $a GET '/Store/Profile').Path '/Store/Login'
        Assert-Equal 'M5 thu hồi cả phiên khác sau đổi mật khẩu' (Invoke-Request $secondSession GET '/Store/Orders').Path '/Store/Login'
        Assert-Equal 'M5 đăng nhập lại bằng mật khẩu mới' (Post-Form $a '/Store/Login' @{Email=$emailA;Password=$newSecret}).Path '/Store/Profile'
        # Dùng duy nhất một định danh fixture không tồn tại để đo ngưỡng bảo vệ của tiến trình IIS QA.
        $loginFields=@{Email=$prefix+'-absent@example.invalid';Password=$secret;__RequestVerificationToken=(Read-Token (Invoke-Request $secondSession GET '/Store/Login'))}
        $beforeLimit=@(1..30 | ForEach-Object { (Invoke-Request $secondSession POST '/Store/Login' $loginFields).Status })
        Assert-Equal 'M5 ba mươi lần sai trả lại biểu mẫu' (@($beforeLimit | Where-Object {$_ -eq 200}).Count) 30
        Assert-Equal 'M5 chặn lượt đăng nhập lỗi thứ 31' (Invoke-Request $secondSession POST '/Store/Login' $loginFields).Status 429
    } finally {
        foreach($buyer in $buyers){$buyer.Dispose()}
        Remove-Item Env:MEDICAL_QA_BROWSER_USER,Env:MEDICAL_QA_BROWSER_PASSWORD,Env:MEDICAL_QA_SALES_MANAGER,Env:MEDICAL_QA_SALES_ADMIN,Env:MEDICAL_QA_SALES_STAFF -ErrorAction SilentlyContinue
        $null=Sql @'
SET XACT_ABORT ON;
IF DB_NAME()<>N'MedicalEquipmentDB_StoreDev' THROW 51000,'Sai database',1;
BEGIN TRAN;
DECLARE @c TABLE(id int PRIMARY KEY); INSERT @c SELECT CustomerId FROM dbo.Customers WHERE Email IN (@a,@b);
DECLARE @o TABLE(id int PRIMARY KEY); INSERT @o SELECT OrderId FROM dbo.SalesOrders WHERE CustomerId IN (SELECT id FROM @c);
DELETE dbo.OrderStatusHistory WHERE OrderId IN (SELECT id FROM @o);
DELETE dbo.SalesOrderItems WHERE OrderId IN (SELECT id FROM @o);
DELETE dbo.SalesOrders WHERE OrderId IN (SELECT id FROM @o);
DELETE dbo.QuoteRequests WHERE CustomerId IN (SELECT id FROM @c);
DELETE dbo.CartItems WHERE CustomerId IN (SELECT id FROM @c);
DELETE dbo.CustomerAddresses WHERE CustomerId IN (SELECT id FROM @c);
DELETE dbo.Customers WHERE CustomerId IN (SELECT id FROM @c);
DELETE dbo.SalesStaff WHERE UserId=@u;
DELETE f FROM dbo.StoreProductPhotos f JOIN dbo.StoreProducts p ON p.ProductId=f.ProductId WHERE p.Sku IN (@x,@y,@unused);
DELETE s FROM dbo.SalesInventory s JOIN dbo.StoreProducts p ON p.ProductId=s.ProductId WHERE p.Sku IN (@x,@y,@unused);
DELETE dbo.StoreProducts WHERE Sku IN (@x,@y,@unused);
COMMIT;
'@ @{a=$emailA;b=$emailB;u=$staffId;x=$skuA;y=$skuB;unused=$prefix+'-UNUSED'}
        Assert-Equal 'M5 đối chiếu 16 bảng cũ sau bán hàng' ((@(Read-DatabaseBaseline) -join '|') -eq ($baseline -join '|')) $true
    }
}
