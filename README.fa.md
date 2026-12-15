# راست‌چین فارسی برای Hermes WebUI

[فارسی](README.fa.md) · [English](README.md)

چیدمان راست‌به‌چپ (RTL) برای پیام‌های چت و کادر نوشتن در Hermes WebUI، با فونت وزیرمتنِ خودمیزبان. برای فارسی ساخته شده، ولی با متن عربی و عبری هم همین‌طور کار می‌کند.

حالت داخلی WebUI با اسم «Right-to-left chat layout» کل ردیف چت را برمی‌گرداند، ولی فاصلهٔ لیست‌ها، لبهٔ نقل‌قول‌ها و جهت جدول‌های Markdown را درست نمی‌کند. نتیجه‌اش بولت‌های بریده‌شده، نقل‌قول در لبهٔ غلط و جدول‌های فنی‌ای بود که ستون‌هایشان برعکس خوانده می‌شد. این افزونه همان هندسهٔ بلوک‌ها را اصلاح می‌کند و فونت را هم self-host می‌کند؛ بقیهٔ رابط دست نمی‌خورد.

## اسکرین‌شات‌ها

فیکسچر مصنوعی (HTML ثابت + استایل واقعی WebUI)؛ هیچ دادهٔ مکالمه‌ای در آن نیست.

**دسکتاپ — قبل**

![قبل، دسکتاپ: بولت‌ها بریده شده‌اند، نقل‌قول سمت چپ، جدول برعکس](docs/screenshots/persian-rtl-before-desktop.png)

**دسکتاپ — بعد**

![بعد، دسکتاپ: بولت‌ها و زیرلیست سمت راست، نقل‌قول راست، جدول چپ‌به‌راست](docs/screenshots/persian-rtl-after-desktop.png)

**باریک (۳۹۰px) — قبل و بعد**

![قبل در ۳۹۰px](docs/screenshots/persian-rtl-before-narrow.png)
![بعد در ۳۹۰px](docs/screenshots/persian-rtl-after-narrow.png)

## پیش‌نیازها

- یک نصب Hermes WebUI با پشتیبانی از افزونه (Settings → Extensions).
- برای installer: ‏`bash`، ‏`curl`، ‏`tar`، ‏`python3`. هیچ build stepای لازم نیست.

## نصب

تک‌خطی (ریپو را دانلود می‌کند؛ clone لازم نیست):

```bash
curl -fsSL https://raw.githubusercontent.com/mortezabahmani/hermes-webui-persian-rtl/main/install.sh | bash
```

یا از روی clone:

```bash
git clone https://github.com/mortezabahmani/hermes-webui-persian-rtl.git
cd hermes-webui-persian-rtl
./install.sh
```

installer پوشهٔ `extension/` را در دایرکتوری state وب‌یوای شما کپی می‌کند (`~/.hermes/webui/extensions/persian-rtl`)، آن را دقیقاً مثل نصب از گالری در `extension-install-manifest.json` ثبت می‌کند و مطمئن می‌شود در لیست غیرفعال‌ها گیر نکرده باشد. مسیر state را خودش پیدا می‌کند؛ اگر روی سرور با کاربر سرویس WebUI اجرا می‌کنید (معمولاً `hermes`) یا مسیرتان جاهای دیگر است، با `--state-dir DIR` مشخصش کنید.

بعد در خود WebUI:

1. **Settings → Preferences → Right-to-left chat layout** را روشن کنید. این تاگل داخلی است که قانون‌های RTL را فعال می‌کند؛ افزونه تاگل جداگانه‌ای اضافه نمی‌کند. خاموش کردنش هم افزونه را متوقف می‌کند: مقدارهای اصلی `dir` روی بلوک‌های چت و کادر نوشتن برگردانده می‌شوند و روشن کردنش دوباره چت را طبقه‌بندی می‌کند.
2. صفحه را یک‌بار hard reload کنید (**Cmd+Shift+R** / **Ctrl+Shift+R**).
3. در **Settings → Extensions** چک کنید که «Persian RTL (Vazirmatn)» فعال باشد.

چند دستور مفید installer:

```bash
./install.sh status        # چه چیزی کجا نصب شده و با کدام فونت
./install.sh --dry-run     # پیش‌نمایش نصب، بدون تغییر
./install.sh --restart     # بعد از تغییر، hermes-webui را هم restart کن (systemd)
./install.sh               # آپدیت: اجرای دوباره یعنی نصب آخرین نسخه
```

## حذف

```bash
./install.sh uninstall
```

فایل‌ها حذف نمی‌شوند؛ به `<webui-state>/extension-backups/persian-rtl-<timestamp>/` منتقل می‌شوند و ثبت افزونه هم پاک می‌شود. وقتی دیگر لازمشان نداشتید بکاپ را دستی پاک کنید. برای حذف کامل:

```bash
./install.sh uninstall --purge --yes
```

## فونت

همراه افزونه: **Vazirmatn** به‌صورت variable font (در `extension/assets/fonts/`)، تحت لایسنس SIL Open Font License 1.1 — متن کامل در `extension/assets/fonts/OFL.txt`. پروژهٔ اصلی: https://github.com/rastikerdar/vazirmatn

خودمیزبان‌بودن اینجا مهم است: نه درخواست به Google Fonts می‌رود، نه به هیچ هاست سومی؛ فونت از همان origin وب‌یوای خودتان لود می‌شود.

### فونت لایسنس‌دار خودتان (اختیاری، فقط محلی)

اگر از قبل فونت لایسنس‌دار دارید — ایران‌سنز معمول‌ترین نمونه‌اش است — می‌توانید روی نمونهٔ خودتان از آن استفاده کنید، بدون اینکه چیزی به این ریپو اضافه شود:

```bash
./install.sh --font iransansx --iransansx-dir /path/to/fonts
```

آن پوشه باید فایل‌های TTF در وزن‌های Regular و Medium و DemiBold (یا SemiBold) و Bold را داشته باشد. installer آن‌ها را در افزونهٔ نصب‌شده کپی و `--persian-rtl-font` را override می‌کند. اجرای بعدی installer هم کار می‌کند: اگر فایل‌ها از قبل در افزونهٔ نصب‌شده باشند، از همان‌جا برشان می‌دارد.

فونت‌های لایسنس‌داری مثل ایران‌سنز قابل انتشار عمومی نیستند. آن‌ها را روی ماشین/نمونهٔ خودتان نگه دارید و هیچ‌وقت وارد یک ریپوی عمومی نکنید. به همین دلیل هم داخل این ریپو نیستند.

## سازوکار

- جاوااسکریپت افزونه هر بلوک متنی (پاراگراف، آیتم لیست، تیتر، نقل‌قول، سلول جدول) را با نسبت حروف فارسی/عربی به لاتین طبقه‌بندی می‌کند و روی بلوک و روی `.msg-body` مقدار `dir` می‌گذارد. جملهٔ فارسی‌ای که با یک اصطلاح انگلیسی مثل `API` شروع می‌شود هم RTL می‌ماند و پیام تمام‌انگلیسی LTR. تیتر داخل پیام RTL اگر هر کاراکتر فارسی/عربی داشته باشد — مثلاً شمارهٔ بخش فارسی قبل از عنوان انگلیسی مثل «۳. Time Series» — جهت پیام را می‌گیرد تا با بقیهٔ تیترها یک‌دست بماند.
- CSS فاصلهٔ لیست‌ها و لبهٔ نقل‌قول را به سمت راست برمی‌گرداند، جدول‌های Markdown را LTR نگه می‌دارد تا ترتیب ستون‌هایی مثل Depth و TVD جابه‌جا نشود، و کد، لینک‌ها، diff، فرمول و خروجی ابزارها را ایزوله می‌کند.
- آپدیت‌های streaming را با یک `MutationObserver` تکی و debounce روی `document.body` دنبال می‌کند تا جواب‌های زنده همان لحظه جهت درست را بگیرند. مشاهدهٔ body به‌جای `#chat` وقتی مهم می‌شود که اپ هنگام عوض کردن سشن ریشهٔ چت را جایگزین می‌کند: observer متصل به گرهٔ قبلی دیگر mutationها را نمی‌بیند و پیام‌های بعدی LTR می‌مانند.
- فونت چت از `--font-conversation` به‌علاوهٔ یک قانون scoped می‌آید، پس skinهایی که روی `.msg-body` فونت می‌گذارند رویش نبرند. سایدبار، تنظیمات و پنل workspace دست نخورده می‌مانند.

## دسترسی‌ها

افزونه‌ها کد محلیِ قابل‌اعتمادند و در origin خود WebUI اجرا می‌شوند. این یکی در `extension/extension.json` این‌ها را اعلام می‌کند:

- DOM: متن چت را می‌خواند و روی بلوک‌ها `dir` می‌گذارد؛ تایپوگرافی چت را تنظیم می‌کند.
- Storage: هیچ‌کدام. تنظیم خاص خودش را ندارد و روی همان تاگل داخلی `chat-content-rtl` سوار است.
- Network: هیچ‌کدام. فونت و دارایی‌ها خودمیزبان‌اند.
- Sidecar یا native host: هیچ‌کدام.

## عیب‌یابی

- **بعد از نصب چیزی عوض نشد.** اول Settings → Preferences → «Right-to-left chat layout» را روشن کنید (افزونه به‌تنهایی جهت صفحه را برنمی‌گرداند)، بعد hard reload. با `./install.sh status` چک کنید؛ اگر `installed: no` داد، installer در state dir دیگری نوشته که WebUI شما از آن نمی‌خواند؛ با `--state-dir` دوباره اجرا کنید.
- **فونت شبیه فونت سیستم است.** در تب Network چک کنید `/extensions/persian-rtl/assets/fonts/Vazirmatn-Variable.ttf` کد `200` بگیرد. ریدایرکت `302` معمولاً یعنی نشست مرورگر تمام شده، نه اینکه فونت خراب باشد.
- **بولت‌ها سمت غلط‌اند.** احتمالاً هنوز روی افزونهٔ قدیمی `vazir-persian-rtl` هستید (یا هیچ‌کدام). installer آن پوشهٔ قدیمی را خودش بکاپ می‌گیرد و ثبتش را حذف می‌کند؛ با `--keep-legacy` این کار را نمی‌کند.
- **آپدیت.** کافی است `./install.sh` را دوباره اجرا کنید؛ نصب قبلی اول در `extension-backups/` بکاپ گرفته می‌شود.

## توسعه

ساختار ریپو:

```text
install.sh          installer تک‌فایلی (install / uninstall / status)
extension/          ورودی به شکل گالری (manifest.json و extension.json)
  assets/           persian-rtl.css و persian-rtl.js و fonts/
docs/screenshots/   شواهد قبل/بعد (فیکسچر مصنوعی)
```

تست دود installer روی یک state dir دورریختنی:

```bash
SB="$(mktemp -d)"; mkdir -p "$SB/state"
./install.sh --state-dir "$SB/state"
./install.sh --state-dir "$SB/state" status
./install.sh --state-dir "$SB/state" uninstall
rm -rf "$SB"
```

## لایسنس

کد: MIT (فایل `LICENSE`). فونت: SIL OFL 1.1 (فایل `extension/assets/fonts/OFL.txt`).

این یک افزونهٔ کامیونیتیِ غیررسمی است و وابسته به Hermes WebUI یا Nous Research نیست.
