"""Additional release-note translations for the 13 interface languages added in 2.11.

The original five languages remain in notes.py. Each version here must provide
all EXTRA_LANGS, with the same change/fix counts and order as its notes.py entry.
Older releases without these translations continue to fall back to English.
"""

EXTRA_LANGS = ["ar", "de", "es", "fr", "id", "it", "ko", "pl", "pt-BR", "ru", "tr", "uk", "vi"]

EXTRA_NOTES = {
    "2.17.1": {
        "ar": {
            "changes": [],
            "fixes": [
                'على جهاز كمبيوتر يبقى متصلًا لأكثر من 12 ساعة تقريبًا، مثل خادم أو جهاز مكتبي يعمل دائمًا، قد ينقطع الاتصال عبر الخدمة الرسمية ويبقى عند «جارٍ الاتصال…» حتى تتم إعادة تشغيل PasteFerry. يجدد PasteFerry الآن وصوله إلى الترحيل في الوقت المناسب، فتبقى هذه الاتصالات تعمل دون إعادة تشغيل.',
                'أثناء اتصال جهازين عبر الترحيل، كان PasteFerry يعيد محاولة الاتصال المباشر كل 30 ثانية، مما قد يستهلك كثيرًا من بيانات الشبكة حيث يتعذر الاتصال المباشر. أصبح يعيد المحاولة بوتيرة أقل تدريجيًا، ويحاول مجددًا بسرعة أكبر بعد تغيّر شبكتك.',
            ],
        },
        "de": {
            "changes": [],
            "fixes": [
                'Auf Computern, die länger als etwa 12 Stunden online blieben, etwa Server oder dauerhaft laufende Desktops, konnten Verbindungen über den offiziellen Dienst abbrechen und danach auf „Verbinden…“ hängen bleiben, bis PasteFerry neu gestartet wurde. PasteFerry erneuert den Relay-Zugang jetzt rechtzeitig, sodass diese Verbindungen ohne Neustart bestehen bleiben.',
                'Während zwei Geräte über das Relay verbunden waren, versuchte PasteFerry alle 30 Sekunden erneut eine direkte Verbindung, was in Netzen ohne mögliche Direktverbindung viel Datenvolumen verbrauchen konnte. Die Versuche werden jetzt immer seltener, und nach einem Netzwerkwechsel wird schneller erneut versucht.',
            ],
        },
        "es": {
            "changes": [],
            "fixes": [
                'En ordenadores que permanecían en línea más de unas 12 horas, como servidores o equipos de escritorio siempre encendidos, las conexiones a través del servicio oficial podían cortarse y quedarse en «Conectando…» hasta reiniciar PasteFerry. Ahora PasteFerry renueva a tiempo su acceso a la retransmisión, así que estas conexiones siguen funcionando sin reiniciar.',
                'Mientras dos dispositivos estaban conectados mediante retransmisión, PasteFerry reintentaba la conexión directa cada 30 segundos, lo que podía consumir muchos datos en redes donde no es posible conectar directamente. Ahora los reintentos son cada vez menos frecuentes y vuelve a intentarlo antes cuando cambia tu red.',
            ],
        },
        "fr": {
            "changes": [],
            "fixes": [
                'Sur un ordinateur resté en ligne plus d’environ 12 heures, comme un serveur ou un poste toujours allumé, les connexions via le service officiel pouvaient se couper puis rester sur « Connexion… » jusqu’au redémarrage de PasteFerry. PasteFerry renouvelle désormais à temps son accès au relais, et ces connexions restent actives sans redémarrage.',
                'Lorsque deux appareils étaient connectés via le relais, PasteFerry retentait une connexion directe toutes les 30 secondes, ce qui pouvait consommer beaucoup de données sur les réseaux où une connexion directe est impossible. Les nouvelles tentatives sont maintenant de plus en plus espacées et reprennent plus tôt après un changement de réseau.',
            ],
        },
        "id": {
            "changes": [],
            "fixes": [
                'Di komputer yang tetap online lebih dari sekitar 12 jam, seperti server atau desktop yang selalu menyala, koneksi melalui layanan resmi bisa terputus lalu tertahan di "Menghubungkan…" sampai PasteFerry dimulai ulang. Kini PasteFerry memperbarui akses relai tepat waktu sehingga koneksi tetap berjalan tanpa perlu memulai ulang.',
                'Saat dua perangkat terhubung melalui relai, PasteFerry mencoba ulang koneksi langsung setiap 30 detik, yang bisa memakan banyak kuota data di jaringan yang tidak memungkinkan koneksi langsung. Kini percobaan ulang makin jarang, dan dicoba lagi lebih cepat setelah jaringan Anda berubah.',
            ],
        },
        "it": {
            "changes": [],
            "fixes": [
                'Sui computer rimasti online per più di circa 12 ore, come server o desktop sempre accesi, le connessioni tramite il servizio ufficiale potevano interrompersi e restare su «Connessione…» fino al riavvio di PasteFerry. Ora PasteFerry rinnova in tempo l’accesso all’inoltro, quindi queste connessioni continuano a funzionare senza riavvio.',
                'Mentre due dispositivi erano collegati tramite inoltro, PasteFerry ritentava la connessione diretta ogni 30 secondi, consumando molto traffico sulle reti in cui la connessione diretta non è possibile. Ora i tentativi diventano sempre meno frequenti e riprendono prima quando cambia la rete.',
            ],
        },
        "ko": {
            "changes": [],
            "fixes": [
                '서버나 항상 켜 두는 데스크톱처럼 약 12시간 넘게 온라인 상태인 컴퓨터에서 공식 서비스를 통한 연결이 끊긴 뒤 PasteFerry를 다시 시작할 때까지 "연결 중…"에 머무를 수 있었습니다. 이제 PasteFerry가 중계 이용 권한을 제때 갱신하므로 다시 시작하지 않아도 연결이 유지됩니다.',
                '두 기기가 중계로 연결되어 있는 동안 PasteFerry가 30초마다 직접 연결을 다시 시도해, 직접 연결이 불가능한 네트워크에서 많은 데이터를 사용할 수 있었습니다. 이제 재시도 간격이 점점 늘어나며, 네트워크가 바뀌면 더 빨리 다시 시도합니다.',
            ],
        },
        "pl": {
            "changes": [],
            "fixes": [
                'Na komputerach pozostających online dłużej niż około 12 godzin, takich jak serwery lub stale włączone komputery stacjonarne, połączenia przez oficjalną usługę mogły się zerwać i pozostać w stanie „Łączenie…” aż do ponownego uruchomienia PasteFerry. Teraz PasteFerry w porę odnawia dostęp do przekaźnika, więc te połączenia działają bez restartu.',
                'Gdy dwa urządzenia były połączone przez przekaźnik, PasteFerry co 30 sekund ponawiał próbę połączenia bezpośredniego, co w sieciach bez takiej możliwości mogło zużywać dużo danych. Teraz kolejne próby są coraz rzadsze, a po zmianie sieci następują szybciej.',
            ],
        },
        "pt-BR": {
            "changes": [],
            "fixes": [
                'Em computadores que ficavam online por mais de cerca de 12 horas, como servidores ou desktops sempre ligados, as conexões pelo serviço oficial podiam cair e ficar em "Conectando…" até o PasteFerry ser reiniciado. Agora o PasteFerry renova a tempo o acesso à retransmissão, e essas conexões continuam funcionando sem reiniciar.',
                'Enquanto dois dispositivos estavam conectados por retransmissão, o PasteFerry tentava de novo a conexão direta a cada 30 segundos, o que podia consumir muitos dados em redes onde a conexão direta não é possível. Agora as novas tentativas ficam cada vez mais espaçadas e voltam a acontecer mais cedo quando sua rede muda.',
            ],
        },
        "ru": {
            "changes": [],
            "fixes": [
                'На компьютерах, которые оставались в сети дольше примерно 12 часов, например на серверах или постоянно включённых ПК, соединения через официальный сервис могли обрываться и зависать в состоянии «Подключение…» до перезапуска PasteFerry. Теперь PasteFerry вовремя обновляет доступ к ретрансляции, и эти соединения продолжают работать без перезапуска.',
                'Пока два устройства были соединены через ретрансляцию, PasteFerry каждые 30 секунд повторял попытку прямого соединения, что могло расходовать много трафика в сетях, где прямое соединение невозможно. Теперь попытки становятся всё реже, а после смены сети повторяются быстрее.',
            ],
        },
        "tr": {
            "changes": [],
            "fixes": [
                'Sunucu veya sürekli açık masaüstü gibi yaklaşık 12 saatten uzun süre çevrim içi kalan bilgisayarlarda, resmi hizmet üzerinden kurulan bağlantılar kopup PasteFerry yeniden başlatılana kadar "Bağlanıyor…" durumunda kalabiliyordu. PasteFerry artık aktarma erişimini zamanında yeniliyor; bu bağlantılar yeniden başlatma gerekmeden çalışmaya devam ediyor.',
                'İki cihaz aktarma üzerinden bağlıyken PasteFerry her 30 saniyede bir doğrudan bağlantıyı yeniden deniyordu; bu, doğrudan bağlantının mümkün olmadığı ağlarda çok veri harcayabiliyordu. Artık denemeler giderek seyrekleşiyor ve ağınız değiştiğinde daha erken yeniden deneniyor.',
            ],
        },
        "uk": {
            "changes": [],
            "fixes": [
                'На комп’ютерах, які залишалися в мережі довше ніж приблизно 12 годин, наприклад на серверах або постійно ввімкнених ПК, з’єднання через офіційний сервіс могли обриватися й зависати в стані «Підключення…» до перезапуску PasteFerry. Тепер PasteFerry вчасно оновлює доступ до ретрансляції, і ці з’єднання працюють без перезапуску.',
                'Поки два пристрої були з’єднані через ретрансляцію, PasteFerry кожні 30 секунд повторював спробу прямого з’єднання, що могло витрачати багато трафіку в мережах, де пряме з’єднання неможливе. Тепер спроби стають дедалі рідшими, а після зміни мережі повторюються швидше.',
            ],
        },
        "vi": {
            "changes": [],
            "fixes": [
                'Trên máy tính trực tuyến liên tục hơn khoảng 12 giờ, như máy chủ hoặc máy để bàn luôn bật, kết nối qua dịch vụ chính thức có thể bị ngắt rồi kẹt ở "Đang kết nối…" cho đến khi khởi động lại PasteFerry. Giờ đây PasteFerry gia hạn quyền chuyển tiếp kịp thời, nên các kết nối này vẫn hoạt động mà không cần khởi động lại.',
                'Khi hai thiết bị kết nối qua chuyển tiếp, PasteFerry thử lại kết nối trực tiếp mỗi 30 giây, có thể tốn nhiều dữ liệu trên mạng không thể kết nối trực tiếp. Giờ đây số lần thử lại thưa dần, và sẽ thử lại sớm hơn khi mạng của bạn thay đổi.',
            ],
        },
    },
    "2.17.0": {
        "ar": {
            "changes": [
                "المساحة المشتركة: فعّل «المساحة المشتركة» من الشريط الجانبي لمزامنة مجلد محلي تلقائيًا بين أجهزة Mac وWindows وLinux المقترنة بالوقت الفعلي أو وفق جدول أو يدويًا، مع معاينة مدمجة وتنقل بلوحة المفاتيح.",
                "حماية سلة المهملات والتعارضات: تُنقل الملفات المحذوفة من جهاز آخر إلى سلة مهملات المساحة المشتركة بدلًا من حذفها نهائيًا، وتتوقف عمليات الحذف الكبيرة غير المتوقعة لطلب التأكيد، وتحفظ التعديلات المتزامنة نسخة تعارض لتجنب فقدان العمل.",
            ],
            "fixes": [],
        },
        "de": {
            "changes": [
                "Gemeinsamer Bereich: Aktiviere den Gemeinsamen Bereich in der Seitenleiste, um einen lokalen Ordner automatisch in Echtzeit, zeitgesteuert oder manuell zwischen gekoppelten Mac-, Windows- und Linux-Computern zu synchronisieren – inklusive integrierter Vorschau und Tastaturnavigation.",
                "Papierkorb- und Konfliktschutz: Auf anderen Computern gelöschte Dateien landen im Papierkorb des Gemeinsamen Bereichs statt endgültig gelöscht zu werden, ungewöhnlich große Löschungen pausieren zur Bestätigung, und gleichzeitige Änderungen legen eine Konfliktkopie an.",
            ],
            "fixes": [],
        },
        "es": {
            "changes": [
                "Espacio compartido: activa Espacio compartido en la barra lateral para sincronizar automáticamente una carpeta local entre tus ordenadores Mac, Windows y Linux emparejados en tiempo real, de forma programada o manual, con vista previa integrada y navegación por teclado.",
                "Papelera y protección contra conflictos: los archivos eliminados desde otro ordenador pasan a la papelera de Espacio compartido en lugar de borrarse definitivamente, las eliminaciones masivas inesperadas se pausan para pedir confirmación y las ediciones simultáneas conservan una copia de conflicto.",
            ],
            "fixes": [],
        },
        "fr": {
            "changes": [
                "Espace partagé : activez l’Espace partagé dans la barre latérale pour synchroniser automatiquement un dossier local entre vos ordinateurs Mac, Windows et Linux associés en temps réel, de manière planifiée ou manuelle, avec aperçu intégré et navigation au clavier.",
                "Corbeille et protection contre les conflits : les fichiers supprimés depuis un autre ordinateur sont déplacés dans la corbeille de l’Espace partagé plutôt que supprimés définitivement, les suppressions massives inattendues demandent confirmation et les modifications simultanées conservent une copie de conflit.",
            ],
            "fixes": [],
        },
        "id": {
            "changes": [
                "Ruang Bersama: aktifkan Ruang Bersama di bilah samping untuk menyinkronkan folder lokal secara otomatis antar komputer Mac, Windows, dan Linux yang dipasangkan secara real time, terjadwal, atau manual, lengkap dengan pratinjau bawaan dan navigasi keyboard.",
                "Perlindungan sampah dan konflik: file yang dihapus dari komputer lain dipindahkan ke tempat sampah Ruang Bersama alih-alih dihapus permanen, penghapusan massal tak terduga dijeda untuk konfirmasi, dan pengeditan bersamaan menyimpan salinan konflik.",
            ],
            "fixes": [],
        },
        "it": {
            "changes": [
                "Spazio condiviso: attiva Spazio condiviso dalla barra laterale per sincronizzare automaticamente una cartella locale tra i computer Mac, Windows e Linux associati in tempo reale, a intervalli o manualmente, con anteprima integrata e navigazione da tastiera.",
                "Cestino e protezione dai conflitti: i file eliminati da un altro computer finiscono nel cestino dello Spazio condiviso invece di essere rimossi definitivamente, le eliminazioni massive impreviste chiedono conferma e le modifiche simultanee mantengono una copia di conflitto.",
            ],
            "fixes": [],
        },
        "ko": {
            "changes": [
                "공유 공간: 왼쪽 사이드바에서 공유 공간을 켜면 선택한 로컬 폴더가 페어링된 Mac, Windows, Linux 컴퓨터 간에 실시간, 주기적 또는 수동으로 자동 동기화되며 내장 미리보기와 키보드 탐색을 지원합니다.",
                "휴지통 및 충돌 보호: 다른 컴퓨터에서 삭제한 파일은 영구 삭제되지 않고 공유 공간 휴지통으로 이동하며, 예상치 못한 대량 삭제는 동기화 전에 확인을 요청하고 동시 편집 시 충돌 복사본을 자동 보관합니다.",
            ],
            "fixes": [],
        },
        "pl": {
            "changes": [
                "Wspólna przestrzeń: włącz Wspólną przestrzeń w pasku bocznym, aby automatycznie synchronizować wybrany folder lokalny między sparowanymi komputerami Mac, Windows i Linux w czasie rzeczywistym, według harmonogramu lub ręcznie, z wbudowanym podglądem i obsługą klawiatury.",
                "Kosz i ochrona przed konfliktami: pliki usunięte na innym komputerze trafiają do kosza Wspólnej przestrzeni zamiast zniknąć na stałe, nieoczekiwane masowe usunięcia wymagają potwierdzenia, a równoczesne edycje zapisują kopię konfliktu.",
            ],
            "fixes": [],
        },
        "pt-BR": {
            "changes": [
                "Espaço compartilhado: ative o Espaço compartilhado na barra lateral para sincronizar automaticamente uma pasta local entre computadores Mac, Windows e Linux pareados em tempo real, de forma agendada ou manual, com visualização integrada e navegação pelo teclado.",
                "Lixeira e proteção contra conflitos: arquivos excluídos em outro computador vão para a lixeira do Espaço compartilhado em vez de serem apagados definitivamente, exclusões em massa inesperadas pausam para confirmação e edições simultâneas mantêm uma cópia de conflito.",
            ],
            "fixes": [],
        },
        "ru": {
            "changes": [
                "Общее пространство: включите «Общее пространство» в боковой панели, чтобы автоматически синхронизировать выбранную локальную папку между связанными компьютерами Mac, Windows и Linux в реальном времени, по расписанию или вручную, со встроенным предпросмотром и навигацией с клавиатуры.",
                "Корзина и защита от конфликтов: файлы, удалённые на другом компьютере, перемещаются в корзину Общего пространства вместо безвозвратного удаления, неожиданное массовое удаление приостанавливается до подтверждения, а одновременное редактирование сохраняет конфликтную копию.",
            ],
            "fixes": [],
        },
        "tr": {
            "changes": [
                "Paylaşılan Alan: Eşleştirilmiş Mac, Windows ve Linux bilgisayarlarınız arasında seçtiğiniz yerel bir klasörü gerçek zamanlı, zamanlanmış veya manuel olarak otomatik senkronize etmek için kenar çubuğundan Paylaşılan Alan’ı açın; dahili önizleme ve klavye gezintisi dahildir.",
                "Çöp kutusu ve çakışma koruması: Başka bir bilgisayardan silinen dosyalar kalıcı olarak silinmek yerine Paylaşılan Alan çöp kutusuna taşınır, beklenmedik toplu silmeler onay için duraklatılır ve eşzamanlı düzenlemelerde çakışma kopyası korunur.",
            ],
            "fixes": [],
        },
        "uk": {
            "changes": [
                "Спільний простір: увімкніть «Спільний простір» на бічній панелі, щоб автоматично синхронізувати вибрану локальну теку між пов’язаними комп’ютерами Mac, Windows і Linux у реальному часі, за розкладом або вручну, із вбудованим попереднім переглядом і навігацією з клавіатури.",
                "Кошик і захист від конфліктів: файли, видалені на іншому комп’ютері, переміщуються до кошика Спільного простору замість безповоротного видалення, неочікуване масове видалення зупиняється для підтвердження, а одночасне редагування зберігає конфліктну копію.",
            ],
            "fixes": [],
        },
        "vi": {
            "changes": [
                "Không gian dùng chung: bật Không gian dùng chung ở thanh bên để tự động đồng bộ thư mục cục bộ giữa các máy Mac, Windows và Linux đã ghép nối theo thời gian thực, định kỳ hoặc thủ công, kèm xem trước tích hợp và điều hướng bằng bàn phím.",
                "Thùng rác và chống xung đột: tệp bị xóa từ máy khác được chuyển vào thùng rác Không gian dùng chung thay vì xóa vĩnh viễn, các đợt xóa hàng loạt bất thường sẽ tạm dừng để xác nhận và chỉnh sửa đồng thời sẽ giữ lại bản sao xung đột.",
            ],
            "fixes": [],
        },
    },
    "2.16.4": {
        "ar": {
            "changes": [
                "قناة تحديثات تجريبية اختيارية: عند توفر إصدار تجريبي يمكنك التبديل بين المستقر والتجريبي مباشرة داخل نافذة التحديث أو من الإعدادات، والعودة إلى المستقر في أي وقت مع الاحتفاظ بالأجهزة المقترنة والسجل والإعدادات.",
            ],
            "fixes": [],
        },
        "de": {
            "changes": [
                "Optionaler Beta-Update-Kanal: Sobald eine Beta-Version verfügbar ist, kannst du direkt im Update-Dialog zwischen Stabil und Beta wechseln oder die Option in den Einstellungen aktivieren und jederzeit ohne Datenverlust zu Stabil zurückkehren.",
            ],
            "fixes": [],
        },
        "es": {
            "changes": [
                "Canal opcional de actualizaciones Beta: cuando haya una versión Beta disponible, podrás cambiar entre Estable y Beta directamente desde la ventana de actualización o en Ajustes, y volver a Estable en cualquier momento conservando tus datos.",
            ],
            "fixes": [],
        },
        "fr": {
            "changes": [
                "Canal de mises à jour Bêta optionnel : lorsqu’une version Bêta est disponible, vous pouvez basculer entre Stable et Bêta directement dans la fenêtre de mise à jour ou dans les réglages, et revenir à Stable à tout moment sans perdre vos données.",
            ],
            "fixes": [],
        },
        "id": {
            "changes": [
                "Saluran pembaruan Beta opsional: saat versi Beta tersedia, Anda dapat beralih antara Stabil dan Beta langsung di dialog pembaruan atau lewat Pengaturan, lalu kembali ke Stabil kapan saja tanpa kehilangan data.",
            ],
            "fixes": [],
        },
        "it": {
            "changes": [
                "Canale opzionale di aggiornamenti Beta: quando è disponibile una Beta puoi passare tra Stabile e Beta direttamente nella finestra di aggiornamento o nelle Impostazioni e tornare a Stabile in qualsiasi momento mantenendo dati e cronologia.",
            ],
            "fixes": [],
        },
        "ko": {
            "changes": [
                "선택형 베타 업데이트 채널: 베타 버전이 있을 때 업데이트 창에서 정식 버전과 베타 버전을 바로 전환하거나 설정에서 베타 수신을 켜고 끌 수 있으며, 페어링과 기록을 유지한 채 언제든 정식 버전으로 돌아갈 수 있습니다.",
            ],
            "fixes": [],
        },
        "pl": {
            "changes": [
                "Opcjonalny kanał aktualizacji Beta: gdy dostępna jest wersja Beta, możesz przełączać się między wersją Stabilną i Betą bezpośrednio w oknie aktualizacji lub w Ustawieniach i w każdej chwili wrócić do Stabilnej bez utraty danych.",
            ],
            "fixes": [],
        },
        "pt-BR": {
            "changes": [
                "Canal opcional de atualizações Beta: quando houver uma versão Beta disponível, você pode alternar entre Estável e Beta diretamente na janela de atualização ou nas Configurações e voltar para a Estável quando quiser mantendo seus dados.",
            ],
            "fixes": [],
        },
        "ru": {
            "changes": [
                "Необязательный бета-канал обновлений: при наличии бета-сборки можно переключаться между стабильной и бета-версией прямо в окне обновления или в настройках и в любой момент вернуться к стабильной версии без потери данных.",
            ],
            "fixes": [],
        },
        "tr": {
            "changes": [
                "İsteğe bağlı Beta güncelleme kanalı: Beta sürümü mevcut olduğunda doğrudan güncelleme penceresinden veya Ayarlar’dan Kararlı ve Beta arasında geçiş yapabilir, verilerinizi koruyarak istediğiniz zaman Kararlı sürüme dönebilirsiniz.",
            ],
            "fixes": [],
        },
        "uk": {
            "changes": [
                "Необов’язковий бета-канал оновлень: за наявності бета-збірки можна перемикатися між стабільною та бета-версією просто у вікні оновлення або в налаштуваннях і будь-коли повернутися до стабільної без втрати даних.",
            ],
            "fixes": [],
        },
        "vi": {
            "changes": [
                "Kênh cập nhật Beta tùy chọn: khi có bản Beta, bạn có thể chuyển giữa Ổn định và Beta ngay trong hộp thoại cập nhật hoặc trong Cài đặt và quay lại bản Ổn định bất cứ lúc nào mà vẫn giữ nguyên dữ liệu.",
            ],
            "fixes": [],
        },
    },
    "2.16.3": {
        "ar": {
            "changes": [],
            "fixes": [
                "عند نسخ ملف بين جهازي Mac مسجلين بنفس Apple ID مع تفعيل الحافظة العامة من Apple، كان قد يتكرر إرسال الملف نفسه باستمرار. لم تعد العناصر المستلمة عبر المزامنة تُعاد عبر الحافظة العامة، بينما يظل النسخ المحلي على Mac يعمل مع iPhone وiPad عبر Handoff.",
            ],
        },
        "de": {
            "changes": [],
            "fixes": [
                "Beim Kopieren einer Datei zwischen zwei Macs mit derselben Apple-ID konnte die Übertragung bei aktivierter Allgemeiner Zwischenablage endlos wiederholt werden. Auf dem Mac empfangene Inhalte werden nicht mehr über die Allgemeine Zwischenablage zurückgespielt, während lokale Kopien auf dem Mac weiterhin per Handoff mit iPhone und iPad funktionieren.",
            ],
        },
        "es": {
            "changes": [],
            "fixes": [
                "Al copiar un archivo entre dos Mac con el mismo Apple ID y el Portapapeles universal activado, la transferencia podía repetirse sin parar. Los elementos sincronizados recibidos en Mac ya no rebotan por el Portapapeles universal, mientras que las copias locales en Mac siguen funcionando con iPhone y iPad mediante Handoff.",
            ],
        },
        "fr": {
            "changes": [],
            "fixes": [
                "Copier un fichier entre deux Mac connectés au même identifiant Apple avec le Presse-papiers universel activé pouvait répéter le transfert en boucle. Les éléments reçus sur Mac ne sont plus renvoyés par le Presse-papiers universel, tandis que vos copies locales sur Mac fonctionnent toujours avec iPhone et iPad via Handoff.",
            ],
        },
        "id": {
            "changes": [],
            "fixes": [
                "Menyalin file antara dua Mac dengan Apple ID yang sama saat Papan Klip Universal Apple aktif dapat mengulang transfer terus-menerus. Item sinkronisasi yang diterima di Mac tidak lagi memantul lewat Papan Klip Universal, sementara salinan lokal di Mac tetap berfungsi dengan iPhone dan iPad melalui Handoff.",
            ],
        },
        "it": {
            "changes": [],
            "fixes": [
                "Copiare un file tra due Mac con lo stesso Apple ID con Appunti condivisi attivo poteva ripetere il trasferimento all’infinito. Gli elementi ricevuti sul Mac non rimbalzano più tramite Appunti condivisi, mentre le copie locali sul Mac continuano a funzionare con iPhone e iPad via Handoff.",
            ],
        },
        "ko": {
            "changes": [],
            "fixes": [
                "같은 Apple ID를 쓰는 두 대의 Mac에서 Apple 공통 클립보드가 켜져 있으면 파일 복사가 계속 반복 전송될 수 있었습니다. 이제 Mac에서 동기화로 받은 항목은 공통 클립보드로 되돌아가지 않으며, Mac에서 직접 복사한 내용은 Handoff로 iPhone과 iPad에서 계속 사용할 수 있습니다.",
            ],
        },
        "pl": {
            "changes": [],
            "fixes": [
                "Kopiowanie pliku między dwoma Macami z tym samym Apple ID przy włączonym Uniwersalnym schowku Apple mogło w kółko powtarzać ten sam transfer. Zsynchronizowane elementy odebrane na Macu nie wracają już przez Uniwersalny schowek, a lokalne kopie na Macu nadal działają z iPhonem i iPadem przez Handoff.",
            ],
        },
        "pt-BR": {
            "changes": [],
            "fixes": [
                "Copiar um arquivo entre dois Macs com o mesmo Apple ID e a Área de Transferência Universal ativada podia repetir a transferência sem parar. Itens sincronizados recebidos no Mac não retornam mais pela Área de Transferência Universal, enquanto suas cópias locais no Mac continuam funcionando com iPhone e iPad via Handoff.",
            ],
        },
        "ru": {
            "changes": [],
            "fixes": [
                "При копировании файла между двумя Mac с одним Apple ID и включённым Универсальным буфером обмена Apple передача могла повторяться по кругу. Полученные по синхронизации элементы на Mac больше не возвращаются через Универсальный буфер обмена, а локальные копии на Mac по-прежнему работают с iPhone и iPad через Handoff.",
            ],
        },
        "tr": {
            "changes": [],
            "fixes": [
                "Aynı Apple Kimliği ile oturum açmış iki Mac arasında Apple Evrensel Pano etkinken dosya kopyalamak aynı aktarımı sürekli tekrarlayabiliyordu. Mac’te eşzamanlamayla alınan öğeler artık Evrensel Pano üzerinden geri dönmez; Mac’teki yerel kopyalarınız ise Handoff ile iPhone ve iPad’de çalışmaya devam eder.",
            ],
        },
        "uk": {
            "changes": [],
            "fixes": [
                "Під час копіювання файлу між двома Mac з одним Apple ID та увімкненим Універсальним буфером обміну Apple передавання могло повторюватися по колу. Синхронізовані елементи, отримані на Mac, більше не повертаються через Універсальний буфер обміну, а локальні копії на Mac і надалі працюють з iPhone та iPad через Handoff.",
            ],
        },
        "vi": {
            "changes": [],
            "fixes": [
                "Khi sao chép tệp giữa hai máy Mac dùng chung Apple ID và bật Bảng nhớ tạm chung của Apple, tệp có thể bị gửi lặp đi lặp lại. Nội dung đồng bộ nhận trên Mac không còn bị dội lại qua Bảng nhớ tạm chung, còn các bản sao cục bộ trên Mac vẫn hoạt động với iPhone và iPad qua Handoff.",
            ],
        },
    },
    "2.16.2": {
        "ar": {
            "changes": [],
            "fixes": [
                "عند النقر على «نسخ» في لوحة المعاينة على الكمبيوتر كانت تظهر رسالة النسخ إلى حافظة الهاتف؛ الآن تظهر رسالة الحافظة العادية.",
                "عند إفلات ملف خارج مربع الإفلات أثناء فتح نافذة إرسال الملفات لم يعد الحدث يتسرّب إلى شاشة إرسال الملفات في الخلفية.",
            ],
        },
        "de": {
            "changes": [],
            "fixes": [
                "Beim Klick auf Kopieren in der Desktop-Vorschau wurde fälschlich die Smartphone-Zwischenablage gemeldet. Auf Mac, Windows und Linux erscheint nun wieder die reguläre Meldung.",
                "Wenn bei geöffnetem Sendedialog eine Datei außerhalb des Drop-Felds abgelegt wurde, reagierte der Hintergrundbildschirm. Hintergrund-Ablageziele sind bei geöffneten Dialogen nun deaktiviert.",
            ],
        },
        "es": {
            "changes": [],
            "fixes": [
                "Al pulsar Copiar en la vista previa de escritorio se mostraba por error el aviso del portapapeles del teléfono. Ahora muestra el aviso normal en Mac, Windows y Linux.",
                "Soltar un archivo fuera del recuadro con el diálogo de envío abierto activaba la pantalla de fondo. Ahora los destinos de arrastre en segundo plano se desactivan mientras haya un diálogo abierto.",
            ],
        },
        "fr": {
            "changes": [],
            "fixes": [
                "Cliquer sur Copier dans l’aperçu sur ordinateur affichait par erreur le message du presse-papiers mobile. Mac, Windows et Linux affichent désormais le message habituel.",
                "Déposer un fichier en dehors du cadre alors qu’une fenêtre d’envoi est ouverte ne déclenche plus l’écran d’envoi en arrière-plan.",
            ],
        },
        "id": {
            "changes": [],
            "fixes": [
                "Mengklik Salin di panel pratinjau komputer sebelumnya menampilkan pesan papan klip ponsel. Di Mac, Windows, dan Linux kini menampilkan pesan papan klip biasa.",
                "Menjatuhkan file di luar kotak saat dialog kirim terbuka tidak lagi menembus dan memicu layar Kirim File di belakangnya.",
            ],
        },
        "it": {
            "changes": [],
            "fixes": [
                "Facendo clic su Copia nell’anteprima su computer compariva per errore il messaggio degli appunti del telefono. Ora su Mac, Windows e Linux appare il messaggio normale.",
                "Rilasciare un file fuori dal riquadro con una finestra di invio aperta non attiva più la schermata di invio sottostante.",
            ],
        },
        "ko": {
            "changes": [],
            "fixes": [
                "데스크톱 미리보기에서 복사를 누를 때 휴대폰 클립보드 안내가 잘못 표시되던 문제를 수정해 일반 클립보드 안내를 표시합니다.",
                "파일 전송 대화상자가 열린 상태에서 점선 영역 밖에 파일을 놓으면 뒤쪽 전송 화면이 반응하던 문제를 수정했습니다.",
            ],
        },
        "pl": {
            "changes": [],
            "fixes": [
                "Kliknięcie Kopiuj w podglądzie na komputerze wyświetlało błędny komunikat o schowku telefonu. Na Macu, Windows i Linuksie pojawia się teraz zwykłe potwierdzenie.",
                "Upuszczenie pliku poza ramką przy otwartym oknie wysyłania nie uruchamia już ekranu wysyłania w tle.",
            ],
        },
        "pt-BR": {
            "changes": [],
            "fixes": [
                "Clicar em Copiar na pré-visualização no computador exibia por engano a mensagem da área de transferência do celular. Agora exibe a confirmação normal no Mac, Windows e Linux.",
                "Soltar um arquivo fora da área tracejada com o diálogo de envio aberto não aciona mais a tela de envio ao fundo.",
            ],
        },
        "ru": {
            "changes": [],
            "fixes": [
                "При нажатии «Копировать» в предпросмотре на компьютере ошибочно показывалось сообщение о буфере обмена телефона. Теперь отображается обычное подтверждение.",
                "Перетаскивание файла мимо рамки при открытом окне отправки больше не срабатывает на экране отправки на заднем плане.",
            ],
        },
        "tr": {
            "changes": [],
            "fixes": [
                "Bilgisayar önizleme panelinde Kopyala’ya tıklandığında yanlışlıkla telefon panosu bildirimi görünüyordu. Artık Mac, Windows ve Linux’ta normal pano bildirimi gösteriliyor.",
                "Gönderme penceresi açıkken dosya bırakma kutusunun dışına bırakıldığında arka plandaki Dosya Gönder ekranının tetiklenmesi sorunu giderildi.",
            ],
        },
        "uk": {
            "changes": [],
            "fixes": [
                "Під час натискання «Копіювати» у перегляді на комп’ютері помилково показувалося повідомлення про буфер обміну телефона. Тепер показується звичайне підтвердження.",
                "Перетягування файлу повз рамку за відкритого вікна надсилання більше не спрацьовує на екрані надсилання на тлі.",
            ],
        },
        "vi": {
            "changes": [],
            "fixes": [
                "Nhấn Sao chép trong khung xem trước trên máy tính trước đây hiển thị nhầm thông báo bảng nhớ tạm điện thoại. Nay hiển thị lại thông báo bảng nhớ tạm bình thường trên Mac, Windows và Linux.",
                "Thả tệp ra ngoài khung khi hộp thoại gửi đang mở sẽ không còn xuyên xuống màn hình Gửi tệp phía sau.",
            ],
        },
    },
    "2.16.1": {
        "ar": {
            "changes": [],
            "fixes": [
                "لم يعد النص المنسوخ وملفات XML المنسقة تُصنَّف بالخطأ على أنها HTML؛ أصبحت معاينة HTML مقتصرة على ملفات .html و.htm فقط، بينما يُعرض النص المنسوخ دائمًا كنص أو كود.",
                "أصلحنا مشكلة وميض معاينة اللصق السريع على Mac ثم تحولها إلى مساحة فارغة؛ أصبحت المعاينات تظهر بثبات.",
            ],
        },
        "de": {
            "changes": [],
            "fixes": [
                "Kopierter formatierter Text und XML wurden mitunter fälschlich als HTML erkannt. Die HTML-Vorschau wird jetzt nur noch für echte .html- und .htm-Dateien verwendet; kopierte Inhalte erscheinen stets als Text oder Code.",
                "Im Schnelleinfügen auf dem Mac konnte die Vorschau kurz aufblitzen und dann leer bleiben. Vorschauen werden dort nun zuverlässig angezeigt.",
            ],
        },
        "es": {
            "changes": [],
            "fixes": [
                "El texto con formato y el XML copiados a veces se mostraban por error como HTML. Ahora solo los archivos .html y .htm usan la vista previa HTML; el texto copiado se previsualiza siempre como texto o código.",
                "Al seleccionar un elemento en Pegado rápido en Mac, la vista previa podía parpadear y quedar en blanco. Ahora se muestra de forma estable.",
            ],
        },
        "fr": {
            "changes": [],
            "fixes": [
                "Du texte mis en forme ou du XML copié pouvait être identifié à tort comme du HTML. L’aperçu HTML est désormais réservé aux fichiers .html et .htm ; le contenu copié s’affiche toujours en texte ou en code.",
                "Sur Mac, l’aperçu dans Collage rapide pouvait clignoter puis devenir vide à la sélection. Les aperçus s’affichent désormais de façon fiable.",
            ],
        },
        "id": {
            "changes": [],
            "fixes": [
                "Teks berformat dan XML yang disalin terkadang salah dikenali sebagai HTML. Kini pratinjau HTML hanya digunakan untuk file .html dan .htm; konten salinan selalu tampil sebagai teks atau kode.",
                "Memperbaiki pratinjau Tempel Cepat di Mac yang sempat berkedip lalu langsung kosong saat memilih item. Pratinjau kini tampil stabil.",
            ],
        },
        "it": {
            "changes": [],
            "fixes": [
                "Il testo formattato e l’XML copiati venivano talvolta etichettati per errore come HTML. Ora l’anteprima HTML è usata solo per i file .html e .htm; il contenuto copiato viene sempre mostrato come testo o codice.",
                "Risolto il problema su Mac in cui l’anteprima di Incolla rapido lampeggiava per un attimo e diventava subito vuota.",
            ],
        },
        "ko": {
            "changes": [],
            "fixes": [
                "서식이 있는 텍스트나 XML을 복사했을 때 HTML로 잘못 인식되던 문제를 수정했습니다. 이제 실제 .html 및 .htm 파일만 HTML 미리보기를 사용하며 복사한 텍스트는 항상 텍스트나 코드로 표시됩니다.",
                "Mac 빠른 붙여넣기에서 항목을 선택할 때 미리보기가 잠깐 깜빡인 뒤 빈 화면이 되던 문제를 수정했습니다.",
            ],
        },
        "pl": {
            "changes": [],
            "fixes": [
                "Skopiowany sformatowany tekst i XML bywały błędnie oznaczane jako HTML. Podgląd HTML działa teraz wyłącznie dla plików .html i .htm; skopiowana treść zawsze wyświetla się jako tekst lub kod.",
                "Naprawiono błąd na Macu, przez który podgląd w Szybkim wklejaniu mignął i natychmiast stawał się pusty.",
            ],
        },
        "pt-BR": {
            "changes": [],
            "fixes": [
                "Textos formatados e XML copiados às vezes eram rotulados por engano como HTML. Agora apenas arquivos .html e .htm usam pré-visualização HTML; conteúdo copiado sempre aparece como texto ou código.",
                "Corrigido o problema no Mac em que a pré-visualização da Colagem rápida piscava e ficava em branco ao selecionar um item.",
            ],
        },
        "ru": {
            "changes": [],
            "fixes": [
                "Скопированный форматированный текст и XML иногда ошибочно определялись как HTML. Теперь HTML-просмотр используется только для файлов .html и .htm, а скопированный текст всегда отображается как текст или код.",
                "Исправлена ошибка на Mac, из-за которой предпросмотр в Быстрой вставке на мгновение появлялся и сразу становился пустым.",
            ],
        },
        "tr": {
            "changes": [],
            "fixes": [
                "Kopyalanan biçimli metin ve XML içerikleri bazen yanlışlıkla HTML olarak algılanıyordu. Artık HTML önizlemesi yalnızca gerçek .html ve .htm dosyalarında kullanılır; kopyalanan içerik her zaman metin veya kod olarak gösterilir.",
                "Mac’te Hızlı Yapıştır önizleme alanında bir öğe seçildiğinde içeriğin anlık görünüp hemen boşalması sorunu giderildi.",
            ],
        },
        "uk": {
            "changes": [],
            "fixes": [
                "Скопійований форматований текст і XML іноді помилково визначалися як HTML. Тепер HTML-перегляд працює лише для файлів .html і .htm, а скопійований вміст завжди показується як текст або код.",
                "Виправлено помилку на Mac, через яку попередній перегляд у Швидкому вставленні на мить з’являвся й одразу ставав порожнім.",
            ],
        },
        "vi": {
            "changes": [],
            "fixes": [
                "Văn bản có định dạng và XML khi sao chép đôi khi bị nhận nhầm thành HTML. Nay chỉ tệp .html và .htm mới dùng xem trước HTML; nội dung sao chép luôn hiển thị dạng văn bản hoặc mã nguồn.",
                "Khắc phục lỗi trên Mac khiến khung xem trước trong Dán nhanh nháy lên rồi trắng xóa khi chọn mục.",
            ],
        },
    },
    "2.16.0": {
        "ar": {
            "changes": [
                "معاينة المحتوى مباشرةً: انقر على أي عنصر في السجل أو المفضلة أو إرسال الملفات أو اللصق السريع أو صفحة الهاتف لمعاينة النصوص والأكواد وMarkdown وHTML والصور وملفات PDF ومستندات Office والفيديو والصوت والمجلدات داخل PasteFerry مباشرةً، مع عرض أبعاد الصورة ومسار الملف وخيار حفظ نسخة.",
                "تجميع السجل حسب اليوم: يتم الآن تجميع عناصر السجل تحت اليوم وأمس والتواريخ السابقة مع عدد العناصر، ويمكنك على الكمبيوتر النقر على عنوان التاريخ لطيّ اليوم أو توسيعه.",
                "عميل سطر أوامر لـ Linux بدون واجهة رسومية: تتيح الحزم الجديدة pasteferry-cli-linux-amd64.tar.gz وarm64.tar.gz تشغيل PasteFerry على خوادم Linux وNAS والحاويات مع أوامر مدمجة للإعداد وإدارة الخدمة والتحديث.",
            ],
            "fixes": [],
        },
        "de": {
            "changes": [
                "Direkte Inhaltsvorschau: Klicke in Verlauf, Favoriten, Dateien senden, Schnelleinfügen oder der Handy-Webseite auf einen Eintrag, um Text, Code, Markdown, HTML, Bilder, PDFs, Office-Dokumente, Videos, Audio und Ordnerstrukturen direkt in PasteFerry anzuzeigen. Bei Bildern siehst du Auflösung, Größe, Format und Dateipfad und kannst das Hintergrundraster umschalten oder eine Kopie speichern.",
                "Verlauf nach Tagen gruppiert: Der Verlauf ordnet Einträge jetzt nach Heute, Gestern und früheren Tagen mit Anzahl. Auf dem Computer kannst du einen Tageskopf anklicken, um den Tag ein- oder auszuklappen.",
                "Headless-Linux-CLI-Client: Mit den neuen Paketen pasteferry-cli-linux-amd64.tar.gz und arm64.tar.gz läuft PasteFerry auch auf Linux-Servern, NAS-Geräten und in Containern ohne Desktop, inklusive Befehlen für Konfiguration, Dienstverwaltung und Updates.",
            ],
            "fixes": [],
        },
        "es": {
            "changes": [
                "Vista previa integrada: Haz clic en cualquier elemento de Historial, Favoritos, Enviar archivos, Pegado rápido o la página web del teléfono para ver texto, código, Markdown, HTML, imágenes, PDF, documentos de Office, vídeos, audio y carpetas directamente en PasteFerry. En imágenes puedes ver resolución, tamaño, formato y ruta, cambiar la cuadrícula de fondo o guardar una copia.",
                "Historial agrupado por día: El historial agrupa ahora los elementos en Hoy, Ayer y fechas anteriores con contador. En tu computadora, haz clic en la cabecera de fecha para contraer o expandir ese día.",
                "Cliente CLI para Linux sin escritorio: Los nuevos paquetes pasteferry-cli-linux-amd64.tar.gz y arm64.tar.gz permiten ejecutar PasteFerry en servidores Linux, NAS y contenedores con comandos integrados de configuración, servicio y actualización.",
            ],
            "fixes": [],
        },
        "fr": {
            "changes": [
                "Aperçu intégré du contenu : Cliquez sur un élément dans Historique, Favoris, Envoyer des fichiers, Collage rapide ou la page web mobile pour prévisualiser texte, code, Markdown, HTML, images, PDF, documents Office, vidéos, audio et dossiers directement dans PasteFerry. Pour les images, affichez résolution, taille, format et chemin, changez la grille de fond ou enregistrez une copie.",
                "Historique regroupé par jour : L’historique classe désormais les éléments par Aujourd’hui, Hier et dates précédentes avec compteur. Sur ordinateur, cliquez sur un en-tête de date pour replier ou déplier la journée.",
                "Client CLI Linux sans bureau : Les nouveaux paquets pasteferry-cli-linux-amd64.tar.gz et arm64.tar.gz permettent d’exécuter PasteFerry sur des serveurs Linux, NAS et conteneurs, avec commandes intégrées de configuration, de service et de mise à jour.",
            ],
            "fixes": [],
        },
        "id": {
            "changes": [
                "Pratinjau konten langsung: Klik item di Riwayat, Favorit, Kirim File, Tempel Cepat, atau halaman web ponsel untuk melihat teks, kode, Markdown, HTML, gambar, PDF, dokumen Office, video, audio, dan struktur folder langsung di dalam PasteFerry. Pada gambar, kamu dapat melihat resolusi, ukuran, format, dan jalur file, mengganti latar kotak-kotak, atau menyimpan salinan.",
                "Riwayat dikelompokkan per hari: Riwayat kini mengelompokkan item berdasarkan Hari ini, Kemarin, dan tanggal sebelumnya beserta jumlahnya. Di komputer, klik judul tanggal untuk melipat atau membukanya.",
                "Klien CLI Linux tanpa desktop: Paket baru pasteferry-cli-linux-amd64.tar.gz dan arm64.tar.gz memungkinkan PasteFerry berjalan di server Linux, NAS, dan kontainer dengan perintah bawaan untuk konfigurasi, layanan, dan pembaruan.",
            ],
            "fixes": [],
        },
        "it": {
            "changes": [
                "Anteprima contenuti integrata: Fai clic su qualsiasi elemento in Cronologia, Preferiti, Invia file, Incolla rapido o nella pagina web del telefono per vedere testo, codice, Markdown, HTML, immagini, PDF, documenti Office, video, audio e cartelle direttamente in PasteFerry. Per le immagini puoi vedere risoluzione, dimensione, formato e percorso, cambiare la griglia di sfondo o salvare una copia.",
                "Cronologia raggruppata per giorno: La cronologia raggruppa ora gli elementi sotto Oggi, Ieri e date precedenti con il conteggio. Su computer, fai clic sull’intestazione della data per comprimere o espandere la giornata.",
                "Client CLI Linux senza desktop: I nuovi pacchetti pasteferry-cli-linux-amd64.tar.gz e arm64.tar.gz consentono di eseguire PasteFerry su server Linux, NAS e container con comandi integrati per configurazione, servizio e aggiornamenti.",
            ],
            "fixes": [],
        },
        "ko": {
            "changes": [
                "콘텐츠 인라인 미리보기: 복사 기록, 즐겨찾기, 파일 전송, 빠른 붙여넣기 및 모바일 웹에서 텍스트, 코드, Markdown, HTML, 이미지, PDF, Office 문서, 동영상·오디오, 폴더 구조를 PasteFerry 안에서 바로 미리 볼 수 있습니다. 이미지는 해상도·크기·형식·파일 경로를 표시하고 배경 격자 전환과 사본 저장을 지원합니다.",
                "복사 기록 날짜별 묶음: 복사 기록이 오늘, 어제 및 날짜별로 개수와 함께 묶여 표시됩니다. 컴퓨터에서는 날짜 헤더를 클릭해 접거나 펼칠 수 있습니다.",
                "데스크톱 없는 Linux용 CLI 클라이언트: 새로 추가된 pasteferry-cli-linux-amd64.tar.gz 및 arm64.tar.gz 패키지로 Linux 서버, NAS, 컨테이너에서 설정·서비스 관리·업데이트 명령과 함께 PasteFerry를 실행할 수 있습니다.",
            ],
            "fixes": [],
        },
        "pl": {
            "changes": [
                "Wbudowany podgląd treści: Kliknij element w Historii, Ulubionych, Wysyłaniu plików, Szybkim wklejaniu lub na stronie mobilnej, aby podejrzeć tekst, kod, Markdown, HTML, obrazy, PDF, dokumenty Office, wideo, audio i foldery bezpośrednio w PasteFerry. Dla obrazów zobaczysz rozdzielczość, rozmiar, format i ścieżkę pliku oraz zapiszesz kopię.",
                "Historia grupowana według dni: Historia grupuje teraz elementy w sekcjach Dzisiaj, Wczoraj i wcześniejsze daty z liczbą wpisów. Na komputerze kliknij nagłówek daty, aby zwinąć lub rozwinąć dzień.",
                "Klient CLI dla Linuksa bez pulpitu: Nowe pakiety pasteferry-cli-linux-amd64.tar.gz i arm64.tar.gz pozwalają uruchamiać PasteFerry na serwerach Linux, NAS i w kontenerach z wbudowanymi poleceniami konfiguracji, usługi i aktualizacji.",
            ],
            "fixes": [],
        },
        "pt-BR": {
            "changes": [
                "Pré-visualização integrada: Clique em qualquer item no Histórico, Favoritos, Enviar arquivos, Colagem rápida ou página web no celular para visualizar texto, código, Markdown, HTML, imagens, PDFs, documentos do Office, vídeos, áudio e pastas direto no PasteFerry. Em imagens, veja resolução, tamanho, formato e caminho, alterne a grade de fundo ou salve uma cópia.",
                "Histórico agrupado por dia: O histórico agora agrupa itens em Hoje, Ontem e datas anteriores com contagem. No computador, clique no cabeçalho da data para recolher ou expandir o dia.",
                "Cliente CLI para Linux sem desktop: Os novos pacotes pasteferry-cli-linux-amd64.tar.gz e arm64.tar.gz permitem rodar o PasteFerry em servidores Linux, NAS e contêineres com comandos integrados para configuração, serviço e atualizações.",
            ],
            "fixes": [],
        },
        "ru": {
            "changes": [
                "Встроенный просмотр содержимого: Нажмите на элемент в Истории, Избранном, Отправке файлов, Быстрой вставке или мобильной веб-странице, чтобы открыть текст, код, Markdown, HTML, изображения, PDF, документы Office, видео, аудио и папки прямо в PasteFerry. Для изображений отображаются разрешение, размер, формат и путь к файлу, есть переключение сетки фона и сохранение копии.",
                "Группировка истории по дням: История теперь группирует записи по разделам Сегодня, Вчера и по датам с количеством записей. На компьютере заголовок даты можно нажать, чтобы свернуть или развернуть день.",
                "Консольный клиент для Linux без графической среды: Новые архивы pasteferry-cli-linux-amd64.tar.gz и arm64.tar.gz позволяют запускать PasteFerry на серверах Linux, NAS и в контейнерах со встроенными командами настройки, службы и обновления.",
            ],
            "fixes": [],
        },
        "tr": {
            "changes": [
                "Uygulama içi içerik önizleme: Geçmiş, Favoriler, Dosya Gönder, Hızlı Yapıştır veya telefon web sayfasındaki bir öğeye tıklayarak metin, kod, Markdown, HTML, görsel, PDF, Office belgeleri, video, ses ve klasör ağaçlarını doğrudan PasteFerry içinde önizleyin. Görsellerde çözünürlük, boyut, biçim ve dosya yolunu görebilir, arka plan ızgarasını değiştirebilir veya kopya kaydedebilirsiniz.",
                "Güne göre gruplanmış geçmiş: Geçmiş artık öğeleri Bugün, Dün ve önceki tarihler altında adet bilgisiyle gruplar. Bilgisayarda gün başlığına tıklayarak o günü daraltabilir veya genişletebilirsiniz.",
                "Masaüstüsüz Linux CLI istemcisi: Yeni pasteferry-cli-linux-amd64.tar.gz ve arm64.tar.gz paketleri, masaüstü ortamı olmayan Linux sunucularında, NAS cihazlarında ve kapsayıcılarda yapılandırma, servis yönetimi ve güncelleme komutlarıyla PasteFerry çalıştırmanızı sağlar.",
            ],
            "fixes": [],
        },
        "uk": {
            "changes": [
                "Вбудований перегляд вмісту: Натисніть елемент в Історії, Вибраному, Надсиланні файлів, Швидкому вставленні або на мобільній вебсторінці, щоб переглянути текст, код, Markdown, HTML, зображення, PDF, документи Office, відео, аудіо й папки просто в PasteFerry. Для зображень показуються роздільність, розмір, формат і шлях до файлу, а також доступні перемикання фонової сітки й збереження копії.",
                "Групування історії за днями: Історія тепер групує записи за розділами Сьогодні, Вчора та датами з кількістю записів. На комп’ютері натисніть заголовок дати, щоб згорнути або розгорнути день.",
                "Консольний клієнт для Linux без стільниці: Нові пакети pasteferry-cli-linux-amd64.tar.gz та arm64.tar.gz дають змогу запускати PasteFerry на серверах Linux, NAS і в контейнерах із вбудованими командами налаштування, служби та оновлення.",
            ],
            "fixes": [],
        },
        "vi": {
            "changes": [
                "Xem trước nội dung trực tiếp: Nhấn vào bất kỳ mục nào trong Lịch sử, Yêu thích, Gửi tệp, Dán nhanh hoặc trang web điện thoại để xem văn bản, mã nguồn, Markdown, HTML, ảnh, PDF, tài liệu Office, video, âm thanh và cây thư mục ngay trong PasteFerry. Với ảnh, bạn có thể xem độ phân giải, dung lượng, định dạng, đường dẫn tệp, đổi nền caro hoặc lưu bản sao.",
                "Nhóm lịch sử theo ngày: Lịch sử nay nhóm mục theo Hôm nay, Hôm qua và các ngày trước kèm số lượng. Trên máy tính, nhấn tiêu đề ngày để thu gọn hoặc mở rộng.",
                "Ứng dụng CLI cho Linux không có giao diện: Gói pasteferry-cli-linux-amd64.tar.gz và arm64.tar.gz mới cho phép chạy PasteFerry trên máy chủ Linux, NAS và container với sẵn lệnh cấu hình, quản lý dịch vụ và cập nhật.",
            ],
            "fixes": [],
        },
    },
    "2.15.1": {'ar': {'changes': [],
        'fixes': ['على Mac وWindows وLinux، افتح الإعدادات ← التخزين وفعّل عدم تنظيف السجل تلقائيًا للاحتفاظ بسجل '
                  'النسخ والمحتوى الذي تم تنزيله على هذا الكمبيوتر. لكل جهاز إعداد مستقل.',
                  'يتضمن README الآن عرضًا متحركًا بالإنجليزية والصينية المبسطة والتركية.']},
 'de': {'changes': [],
        'fixes': ['Öffne unter Mac, Windows oder Linux Einstellungen → Speicher und aktiviere „Verlauf nie automatisch '
                  'bereinigen“, um den Kopierverlauf und seine heruntergeladenen Inhalte auf diesem Computer zu '
                  'behalten. Die Einstellung gilt pro Gerät.',
                  'Die README enthält jetzt eine animierte Anleitung auf Englisch, vereinfachtem Chinesisch und '
                  'Türkisch.']},
 'es': {'changes': [],
        'fixes': ['En Mac, Windows y Linux, abre Ajustes → Almacenamiento y activa la opción de no limpiar el '
                  'historial para conservar el historial de copias y su contenido descargado en esa computadora. Cada '
                  'dispositivo tiene su propio ajuste.',
                  'El README ahora incluye una demostración animada en inglés, chino simplificado y turco.']},
 'fr': {'changes': [],
        'fixes': ['Sur Mac, Windows et Linux, ouvrez Réglages → Stockage et activez l’option permettant de ne jamais '
                  'nettoyer l’historique pour conserver les copies et leur contenu téléchargé sur cet ordinateur. Le '
                  'réglage est propre à chaque appareil.',
                  'Le README propose désormais une démonstration animée en anglais, chinois simplifié et turc.']},
 'id': {'changes': [],
        'fixes': ['Di Mac, Windows, dan Linux, buka Pengaturan → Penyimpanan lalu aktifkan opsi untuk tidak '
                  'membersihkan riwayat secara otomatis agar riwayat salinan dan konten unduhannya tetap tersimpan di '
                  'komputer ini. Pengaturannya terpisah untuk setiap perangkat.',
                  'README kini menyertakan panduan animasi dalam bahasa Inggris, Mandarin Sederhana, dan Turki.']},
 'it': {'changes': [],
        'fixes': ['Su Mac, Windows e Linux, apri Impostazioni → Archiviazione e attiva l’opzione per non pulire mai la '
                  'cronologia, così da conservare le copie e i relativi contenuti scaricati sul computer. Ogni '
                  'dispositivo ha la propria impostazione.',
                  'Il README include ora una dimostrazione animata in inglese, cinese semplificato e turco.']},
 'ko': {'changes': [],
        'fixes': ['Mac, Windows, Linux에서도 복사 기록을 계속 보관할 수 있습니다. 설정 → 저장 공간에서 기록 자동 정리 안 함을 켜면 이 컴퓨터의 기록과 다운로드된 내용을 '
                  '보관합니다. 기기별로 설정하세요.',
                  'README에 영어, 중국어 간체, 튀르키예어로 된 애니메이션 사용 안내가 추가되었습니다.']},
 'pl': {'changes': [],
        'fixes': ['Na Macu, w Windows i Linuksie otwórz Ustawienia → Pamięć i włącz opcję wyłączającą automatyczne '
                  'czyszczenie historii, aby zachować historię kopiowania i pobrane treści na tym komputerze. Każde '
                  'urządzenie ma własne ustawienie.',
                  'README zawiera teraz animowany pokaz w języku angielskim, chińskim uproszczonym i tureckim.']},
 'pt-BR': {'changes': [],
           'fixes': ['No Mac, Windows e Linux, abra Configurações → Armazenamento e ative a opção de nunca limpar o '
                     'histórico para manter as cópias e o conteúdo baixado neste computador. A configuração é '
                     'individual para cada dispositivo.',
                     'O README agora inclui uma demonstração animada em inglês, chinês simplificado e turco.']},
 'ru': {'changes': [],
        'fixes': ['На Mac, Windows и Linux откройте Настройки → Хранилище и включите сохранение истории без '
                  'автоматической очистки, чтобы хранить историю копирования и загруженные данные на этом компьютере. '
                  'Параметр задаётся отдельно на каждом устройстве.',
                  'В README добавлена анимированная демонстрация на английском, упрощённом китайском и турецком '
                  'языках.']},
 'tr': {'changes': [],
        'fixes': ['Mac, Windows ve Linux’ta Ayarlar → Depolama bölümünden Geçmişi otomatik temizleme seçeneğini açarak '
                  'kopyalama geçmişini ve indirilen içeriği bu bilgisayarda saklayabilirsiniz. Her cihazın ayarı '
                  'ayrıdır.',
                  'README artık İngilizce, Basitleştirilmiş Çince ve Türkçe animasyonlu bir kullanım gösterimi '
                  'içeriyor.']},
 'uk': {'changes': [],
        'fixes': ['На Mac, Windows і Linux відкрийте Налаштування → Сховище та ввімкніть збереження історії без '
                  'автоматичного очищення, щоб залишати історію копіювання й завантажений вміст на цьому комп’ютері. '
                  'Параметр задається окремо для кожного пристрою.',
                  'README тепер містить анімовану демонстрацію англійською, спрощеною китайською та турецькою '
                  'мовами.']},
 'vi': {'changes': [],
        'fixes': ['Trên Mac, Windows và Linux, mở Cài đặt → Lưu trữ rồi bật tùy chọn không tự động dọn lịch sử để giữ '
                  'lịch sử sao chép và nội dung đã tải xuống trên máy tính này. Mỗi thiết bị có cài đặt riêng.',
                  'README hiện có hướng dẫn hoạt hình bằng tiếng Anh, tiếng Trung giản thể và tiếng Thổ Nhĩ Kỳ.']}},
    "2.15.0": {
        "ar": {"changes": ["يمكن لهاتف Android الاقتران بهاتف Android آخر أو بكمبيوتر على شبكة مختلفة وتبادل النصوص والملفات معه. فعّل الخدمة على كلا الجهازين ليحاول PasteFerry الاتصال مباشرةً."], "fixes": []},
        "de": {"changes": ["Android kann sich mit einem anderen Android-Gerät oder einem Computer in einem anderen Netzwerk koppeln und Texte und Dateien austauschen. Aktiviere den Dienst auf beiden Geräten, damit PasteFerry eine Direktverbindung versucht."], "fixes": []},
        "es": {"changes": ["Android puede vincularse con otro dispositivo Android o con una computadora en otra red e intercambiar texto y archivos. Activa el servicio en ambos dispositivos para que PasteFerry intente una conexión directa."], "fixes": []},
        "fr": {"changes": ["Sur Android, vous pouvez associer un autre appareil Android ou un ordinateur sur un autre réseau et échanger du texte et des fichiers. Activez le service sur les deux appareils pour que PasteFerry tente une connexion directe."], "fixes": []},
        "id": {"changes": ["Android dapat dipasangkan dengan perangkat Android lain atau komputer di jaringan berbeda untuk bertukar teks dan file. Aktifkan Layanan pada kedua perangkat agar PasteFerry mencoba koneksi langsung."], "fixes": []},
        "it": {"changes": ["Android può abbinarsi a un altro dispositivo Android o a un computer su un’altra rete per scambiare testo e file. Attiva il Servizio su entrambi i dispositivi affinché PasteFerry tenti una connessione diretta."], "fixes": []},
        "ko": {"changes": ["Android 기기는 다른 네트워크에 있는 Android 기기나 컴퓨터와 페어링하고 텍스트와 파일을 주고받을 수 있습니다. 두 기기에서 서비스를 켜면 PasteFerry가 직접 연결을 시도합니다."], "fixes": []},
        "pl": {"changes": ["Urządzenie z Androidem może sparować się z innym urządzeniem z Androidem lub komputerem w innej sieci i wymieniać tekst oraz pliki. Włącz Usługę na obu urządzeniach, aby PasteFerry spróbował połączyć je bezpośrednio."], "fixes": []},
        "pt-BR": {"changes": ["No Android, você pode emparelhar outro dispositivo Android ou um computador em outra rede e trocar textos e arquivos. Ative o Serviço nos dois dispositivos para o PasteFerry tentar uma conexão direta."], "fixes": []},
        "ru": {"changes": ["Android может создать пару с другим устройством Android или компьютером в другой сети и обмениваться текстом и файлами. Включите службу на обоих устройствах, чтобы PasteFerry попробовал установить прямое соединение."], "fixes": []},
        "tr": {"changes": ["Android, başka bir ağdaki Android cihazla veya bilgisayarla eşleşip metin ve dosya alışverişi yapabilir. PasteFerry'nin doğrudan bağlantı kurmayı denemesi için iki cihazda da Hizmet’i açın."], "fixes": []},
        "uk": {"changes": ["Пристрій Android може створити пару з іншим пристроєм Android або комп’ютером в іншій мережі й обмінюватися текстом і файлами. Увімкніть службу на обох пристроях, щоб PasteFerry спробував встановити пряме з’єднання."], "fixes": []},
        "vi": {"changes": ["Android có thể ghép đôi với thiết bị Android khác hoặc máy tính ở mạng khác để trao đổi văn bản và tệp. Bật Dịch vụ trên cả hai thiết bị để PasteFerry thử kết nối trực tiếp."], "fixes": []},
    },
    "2.14.3": {
        "ar": {"changes": [], "fixes": [
            "إذا تعذّرت قراءة المحتوى المنسوخ، فلن يُضاف عنصر فارغ إلى السجل ولن يصل عنصر فارغ إلى أجهزتك الأخرى. وعلى Linux، إذا تعذّرت قراءة النص المنسّق تتم مزامنة النص العادي بدلًا منه.",
            "على Linux، لم يعد إغلاق التطبيق الذي نسخت منه يضيف المحتوى نفسه إلى السجل مرة أخرى أو يرسله إلى أجهزتك الأخرى مرة ثانية.",
            "لم يعد المحتوى الوارد من جهاز آخر يُعاد إرساله عندما يضعه مدير الحافظة أو أداة سطح المكتب البعيد أو النظام في الحافظة من جديد، فلا يظهر العنصر نفسه مرارًا على الجهازين ولا تُنقل الملفات مرتين.",
        ]},
        "de": {"changes": [], "fixes": [
            "Lässt sich kopierter Inhalt nicht lesen, entsteht im Verlauf kein leerer Eintrag mehr, und andere Geräte erhalten keinen leeren Eintrag. Unter Linux wird formatierter Text, der sich nicht lesen lässt, als reiner Text synchronisiert.",
            "Unter Linux erscheint derselbe Inhalt nach dem Schließen der App, aus der kopiert wurde, nicht noch einmal im Verlauf und wird nicht erneut an andere Geräte gesendet.",
            "Inhalte von einem anderen Gerät werden nicht mehr zurückgeschickt, wenn ein Zwischenablage-Manager, ein Remotedesktop-Tool oder das System sie erneut in die Zwischenablage legt. Derselbe Eintrag taucht nicht mehr immer wieder auf beiden Geräten auf, und Dateien werden nicht doppelt übertragen.",
        ]},
        "es": {"changes": [], "fixes": [
            "Si no se puede leer el contenido copiado, ya no aparece un elemento vacío en el Historial ni se envía a tus otros dispositivos. En Linux, si no se puede leer el texto con formato, se sincroniza el texto sin formato.",
            "En Linux, al cerrar la app desde la que copiaste, el mismo contenido ya no se añade de nuevo al Historial ni se vuelve a enviar a tus otros dispositivos.",
            "El contenido recibido de otro dispositivo ya no se devuelve cuando un gestor del portapapeles, una herramienta de escritorio remoto o el sistema lo vuelve a poner en el portapapeles. El mismo elemento ya no aparece una y otra vez en ambos dispositivos y los archivos no se transfieren dos veces.",
        ]},
        "fr": {"changes": [], "fixes": [
            "Si le contenu copié ne peut pas être lu, l’Historique ne reçoit plus d’élément vide, et vos autres appareils non plus. Sous Linux, si le texte mis en forme ne peut pas être lu, c’est le texte brut qui est synchronisé.",
            "Sous Linux, fermer l’app depuis laquelle vous avez copié n’ajoute plus le même contenu à l’Historique et ne le renvoie plus à vos autres appareils.",
            "Le contenu reçu d’un autre appareil n’est plus renvoyé quand un gestionnaire de presse-papiers, un outil de bureau à distance ou le système le remet dans le presse-papiers. Le même élément ne réapparaît plus sans cesse sur les deux appareils et les fichiers ne sont plus transférés deux fois.",
        ]},
        "id": {"changes": [], "fixes": [
            "Jika konten yang disalin tidak bisa dibaca, Riwayat tidak lagi mendapat item kosong dan perangkat lain tidak lagi menerimanya. Di Linux, jika teks berformat tidak bisa dibaca, teks biasanya yang disinkronkan.",
            "Di Linux, menutup aplikasi tempat Anda menyalin tidak lagi menambahkan konten yang sama ke Riwayat atau mengirimkannya lagi ke perangkat lain.",
            "Konten dari perangkat lain tidak lagi dikirim balik saat pengelola papan klip, alat desktop jarak jauh, atau sistem menaruhnya lagi di papan klip. Item yang sama tidak lagi muncul berulang kali di kedua perangkat dan file tidak ditransfer dua kali.",
        ]},
        "it": {"changes": [], "fixes": [
            "Se il contenuto copiato non si può leggere, nella Cronologia non compare più un elemento vuoto e gli altri dispositivi non lo ricevono. Su Linux, se il testo formattato non si può leggere, viene sincronizzato il testo semplice.",
            "Su Linux, chiudere l’app da cui hai copiato non aggiunge più lo stesso contenuto alla Cronologia e non lo invia di nuovo agli altri dispositivi.",
            "I contenuti ricevuti da un altro dispositivo non vengono più rimandati indietro quando un gestore degli appunti, uno strumento di desktop remoto o il sistema li rimette negli appunti. Lo stesso elemento non ricompare più di continuo su entrambi i dispositivi e i file non vengono trasferiti due volte.",
        ]},
        "ko": {"changes": [], "fixes": [
            "복사한 내용을 읽을 수 없을 때 기록에 빈 항목이 추가되거나 다른 기기로 빈 항목이 전송되지 않습니다. Linux에서 서식 있는 텍스트를 읽을 수 없으면 일반 텍스트를 동기화합니다.",
            "Linux에서 복사한 앱을 닫아도 같은 내용이 기록에 다시 추가되거나 다른 기기로 다시 전송되지 않습니다.",
            "다른 기기에서 받은 내용을 클립보드 관리자, 원격 데스크톱 도구 또는 시스템이 클립보드에 다시 넣어도 되돌려 보내지 않습니다. 같은 항목이 두 기기에 계속 나타나거나 파일이 두 번 전송되지 않습니다.",
        ]},
        "pl": {"changes": [], "fixes": [
            "Jeśli skopiowanej treści nie da się odczytać, w Historii nie pojawia się już pusty wpis, a inne urządzenia go nie otrzymują. W Linuksie, gdy nie da się odczytać tekstu sformatowanego, synchronizowany jest zwykły tekst.",
            "W Linuksie zamknięcie aplikacji, z której skopiowano treść, nie dodaje jej ponownie do Historii ani nie wysyła jej drugi raz na inne urządzenia.",
            "Treść otrzymana z innego urządzenia nie jest już odsyłana, gdy menedżer schowka, narzędzie pulpitu zdalnego lub system ponownie umieści ją w schowku. Ten sam wpis nie pojawia się już w kółko na obu urządzeniach, a pliki nie są przesyłane dwa razy.",
        ]},
        "pt-BR": {"changes": [], "fixes": [
            "Se o conteúdo copiado não puder ser lido, o Histórico não ganha mais um item vazio e os outros dispositivos não o recebem. No Linux, se o texto formatado não puder ser lido, o texto simples é sincronizado.",
            "No Linux, fechar o app de onde você copiou não adiciona mais o mesmo conteúdo ao Histórico nem o envia de novo aos outros dispositivos.",
            "O conteúdo recebido de outro dispositivo não é mais enviado de volta quando um gerenciador de área de transferência, uma ferramenta de área de trabalho remota ou o sistema o coloca de novo na área de transferência. O mesmo item não aparece mais repetidamente nos dois dispositivos e os arquivos não são transferidos duas vezes.",
        ]},
        "ru": {"changes": [], "fixes": [
            "Если скопированное содержимое не удаётся прочитать, в Истории больше не появляется пустая запись, и другие устройства её не получают. В Linux, если не удаётся прочитать форматированный текст, синхронизируется обычный текст.",
            "В Linux после закрытия приложения, из которого вы копировали, то же содержимое больше не добавляется в Историю повторно и не отправляется на другие устройства ещё раз.",
            "Содержимое с другого устройства больше не отправляется обратно, когда менеджер буфера обмена, программа удалённого рабочего стола или система снова помещает его в буфер обмена. Одна и та же запись больше не появляется снова и снова на обоих устройствах, а файлы не передаются дважды.",
        ]},
        "tr": {"changes": [], "fixes": [
            "Kopyalanan içerik okunamadığında Geçmiş’e artık boş öğe eklenmez ve diğer cihazlara boş öğe gönderilmez. Linux’ta biçimli metin okunamazsa düz metin eşitlenir.",
            "Linux’ta kopyaladığınız uygulamayı kapattığınızda aynı içerik Geçmiş’e yeniden eklenmez ve diğer cihazlara tekrar gönderilmez.",
            "Başka bir cihazdan gelen içerik, bir pano yöneticisi, uzak masaüstü aracı veya sistem onu panoya yeniden koyduğunda artık geri gönderilmez. Aynı öğe iki cihazda tekrar tekrar görünmez ve dosyalar iki kez aktarılmaz.",
        ]},
        "uk": {"changes": [], "fixes": [
            "Якщо скопійований вміст не вдається прочитати, в Історії більше не з’являється порожній запис, і інші пристрої його не отримують. У Linux, якщо не вдається прочитати форматований текст, синхронізується звичайний текст.",
            "У Linux після закриття застосунку, з якого ви копіювали, той самий вміст більше не додається до Історії вдруге й не надсилається на інші пристрої ще раз.",
            "Вміст з іншого пристрою більше не надсилається назад, коли менеджер буфера обміну, програма віддаленого робочого столу або система знову кладе його в буфер обміну. Той самий запис більше не з’являється знову й знову на обох пристроях, а файли не передаються двічі.",
        ]},
        "vi": {"changes": [], "fixes": [
            "Nếu không đọc được nội dung đã sao chép, Lịch sử không còn thêm mục trống và các thiết bị khác cũng không nhận mục trống. Trên Linux, nếu không đọc được văn bản có định dạng, văn bản thuần sẽ được đồng bộ.",
            "Trên Linux, khi đóng ứng dụng bạn đã sao chép, cùng nội dung đó không còn được thêm lại vào Lịch sử hay gửi lại tới các thiết bị khác.",
            "Nội dung nhận từ thiết bị khác không còn bị gửi ngược lại khi trình quản lý bộ nhớ tạm, công cụ máy tính từ xa hoặc hệ thống đặt lại nó vào bộ nhớ tạm. Cùng một mục không còn xuất hiện lặp lại trên cả hai thiết bị và tệp không bị truyền hai lần.",
        ]},
    },
    "2.14.2": {
        "ar": {"changes": [], "fixes": [
            "إذا كانت الخدمة الرسمية مفعّلة على الجهازين وتعذّر الاتصال المباشر، يحاول PasteFerry تلقائيًا توصيلهما عبر الخدمة.",
            "على الكمبيوتر، يظهر «جارٍ الاتصال» في صفحتي إرسال الملفات والأصدقاء إذا كان الجهاز الآخر متصلًا بالإنترنت ولم يتصل الجهازان بعد.",
        ]},
        "de": {"changes": [], "fixes": [
            "Ist der offizielle Dienst auf beiden Geräten aktiviert und klappt die direkte Verbindung nicht, versucht PasteFerry automatisch, die Geräte über den Dienst zu verbinden.",
            "Auf dem Computer steht unter „Dateien senden“ und „Freunde“ jetzt „Verbindung wird hergestellt“, wenn das andere Gerät online ist und die Geräte noch nicht verbunden sind.",
        ]},
        "es": {"changes": [], "fixes": [
            "Si el servicio oficial está activado en ambos dispositivos y no se pueden conectar directamente, PasteFerry intenta conectarlos automáticamente a través del servicio.",
            "En el ordenador, Enviar archivos y Amigos muestran «Conectando…» si el otro dispositivo está en línea y los dos aún no se han conectado.",
        ]},
        "fr": {"changes": [], "fixes": [
            "Si le service officiel est activé sur les deux appareils et qu’ils ne parviennent pas à se connecter directement, PasteFerry essaie automatiquement de les relier via ce service.",
            "Sur ordinateur, les écrans d’envoi de fichiers et d’amis affichent « Connexion en cours » si l’autre appareil est en ligne et que les deux appareils ne sont pas encore connectés.",
        ]},
        "id": {"changes": [], "fixes": [
            "Jika layanan resmi aktif di kedua perangkat dan keduanya tidak bisa terhubung langsung, PasteFerry otomatis mencoba menghubungkannya lewat layanan resmi.",
            "Di komputer, halaman Kirim File dan Teman menampilkan “Menghubungkan” jika perangkat lain online dan kedua perangkat belum terhubung.",
        ]},
        "it": {"changes": [], "fixes": [
            "Se il servizio ufficiale è attivo su entrambi i dispositivi e la connessione diretta non riesce, PasteFerry prova automaticamente a collegarli tramite il servizio.",
            "Sul computer, le schermate Invia file e Amici mostrano «Connessione in corso» se l’altro dispositivo è online e i due dispositivi non si sono ancora collegati.",
        ]},
        "ko": {"changes": [], "fixes": [
            "두 기기에서 공식 서비스를 켜 둔 상태로 직접 연결이 안 되면, PasteFerry가 공식 서비스를 통해 자동으로 연결을 시도합니다.",
            "상대 기기가 온라인이지만 두 기기가 아직 연결되지 않았다면, 컴퓨터의 파일 보내기와 친구 화면에 ‘연결 중’으로 표시됩니다.",
        ]},
        "pl": {"changes": [], "fixes": [
            "Jeśli oficjalna usługa jest włączona na obu urządzeniach, a połączenie bezpośrednie się nie uda, PasteFerry automatycznie spróbuje połączyć je przez tę usługę.",
            "Na komputerze w widokach wysyłania plików i znajomych pojawia się „Łączenie…”, jeśli drugie urządzenie jest online, a oba urządzenia jeszcze się nie połączyły.",
        ]},
        "pt-BR": {"changes": [], "fixes": [
            "Se o serviço oficial estiver ativado nos dois dispositivos e eles não conseguirem se conectar diretamente, o PasteFerry tenta conectá-los automaticamente pelo serviço.",
            "No computador, as telas Enviar arquivos e Amigos mostram “Conectando…” se o outro dispositivo estiver online e os dois ainda não estiverem conectados.",
        ]},
        "ru": {"changes": [], "fixes": [
            "Если на обоих устройствах включён официальный сервис и напрямую подключиться не удалось, PasteFerry автоматически попробует соединить их через этот сервис.",
            "На компьютере в окне отправки файлов и в списке друзей появится «Подключение…», если другое устройство в сети, а соединение между устройствами ещё не установлено.",
        ]},
        "tr": {"changes": [], "fixes": [
            "Resmî hizmet iki cihazda da açıksa ve cihazlar doğrudan bağlanamazsa PasteFerry onları hizmet üzerinden otomatik olarak bağlamayı dener.",
            "Karşı cihaz çevrimiçiyse ve iki cihaz henüz bağlanmadıysa bilgisayardaki Dosya Gönder ve Arkadaşlar ekranlarında “Bağlanıyor…” yazar.",
        ]},
        "uk": {"changes": [], "fixes": [
            "Якщо на обох пристроях увімкнено офіційну службу, а підключитися напряму не вдалося, PasteFerry автоматично спробує з’єднати їх через цю службу.",
            "На комп’ютері у вікні надсилання файлів і в списку друзів з’явиться «Підключення…», якщо інший пристрій онлайн, а пристрої ще не з’єдналися.",
        ]},
        "vi": {"changes": [], "fixes": [
            "Nếu cả hai thiết bị đã bật dịch vụ chính thức mà không kết nối trực tiếp được, PasteFerry sẽ tự động thử kết nối chúng qua dịch vụ này.",
            "Trên máy tính, màn hình Gửi tệp và Bạn bè hiển thị “Đang kết nối…” nếu thiết bị kia đang trực tuyến và hai thiết bị chưa kết nối với nhau.",
        ]},
    },
    "2.14.1": {
        "ar": {"changes": ["عناصر تحكم الخدمة: تظهر صفحة الخدمة دائمًا في الشريط الجانبي لسطح المكتب حتى عندما تكون الخدمة الرسمية متوقفة. يمكن تفعيلها من مفتاح أعلى الصفحة أو الزر في وسطها، ويظل مفتاح الإعدادات متاحًا."], "fixes": []},
        "de": {"changes": ["Dienststeuerung: Die Dienstseite bleibt in der Seitenleiste sichtbar, auch wenn der offizielle Dienst ausgeschaltet ist. Er lässt sich oben auf der Seite oder über die Schaltfläche in der Mitte aktivieren; der Schalter in den Einstellungen bleibt verfügbar."], "fixes": []},
        "es": {"changes": ["Controles del servicio: la página Servicio permanece en la barra lateral aunque el servicio oficial esté desactivado. Actívalo con el interruptor superior o el botón central; el control de Ajustes sigue disponible."], "fixes": []},
        "fr": {"changes": ["Commandes du service : la page Service reste dans la barre latérale même lorsque le service officiel est désactivé. Activez-le avec l’interrupteur en haut de la page ou le bouton central ; le réglage existant reste disponible."], "fixes": []},
        "id": {"changes": ["Kontrol layanan: Halaman Layanan tetap ada di bilah samping desktop saat layanan resmi nonaktif. Aktifkan lewat sakelar di bagian atas halaman atau tombol di tengah; kontrol di Pengaturan tetap tersedia."], "fixes": []},
        "it": {"changes": ["Controlli del servizio: la pagina Servizio resta nella barra laterale anche quando il servizio ufficiale è disattivato. Attivalo con l’interruttore in alto o il pulsante al centro; il controllo nelle Impostazioni resta disponibile."], "fixes": []},
        "ko": {"changes": ["서비스 제어: 공식 서비스가 꺼져 있어도 데스크톱 사이드바에 서비스 페이지가 표시됩니다. 페이지 상단 스위치나 가운데 버튼으로 켤 수 있으며 설정의 기존 스위치도 계속 사용할 수 있습니다."], "fixes": []},
        "pl": {"changes": ["Sterowanie usługą: strona Usługa pozostaje w pasku bocznym, gdy oficjalna usługa jest wyłączona. Można ją włączyć przełącznikiem u góry strony lub przyciskiem pośrodku; przełącznik w Ustawieniach nadal działa."], "fixes": []},
        "pt-BR": {"changes": ["Controles do serviço: a página Serviço permanece na barra lateral mesmo quando o serviço oficial está desativado. Ative-o pela chave no topo da página ou pelo botão central; o controle em Configurações continua disponível."], "fixes": []},
        "ru": {"changes": ["Управление службой: страница службы остаётся на боковой панели, даже когда официальная служба выключена. Включить её можно переключателем вверху страницы или кнопкой в центре; настройка в параметрах также доступна."], "fixes": []},
        "tr": {"changes": ["Hizmet kontrolleri: Resmî hizmet kapalıyken de Hizmet sayfası masaüstü kenar çubuğunda görünür. Sayfanın üstündeki anahtar veya ortadaki düğmeyle açılabilir; Ayarlar'daki mevcut anahtar da kullanılabilir."], "fixes": []},
        "uk": {"changes": ["Керування службою: сторінка служби залишається на бічній панелі, навіть коли офіційну службу вимкнено. Її можна ввімкнути перемикачем угорі сторінки або кнопкою посередині; налаштування в параметрах також доступне."], "fixes": []},
        "vi": {"changes": ["Điều khiển dịch vụ: Trang Dịch vụ luôn có trong thanh bên trên máy tính ngay cả khi dịch vụ chính thức đang tắt. Bật từ công tắc ở đầu trang hoặc nút ở giữa; công tắc trong Cài đặt vẫn dùng được."], "fixes": []},
    },
    "2.14.0": {'ar': {'changes': ['نجاح أكبر في الاتصال المباشر: في الشبكات التي تضم عدة خطوط إنترنت، يعثر PasteFerry الآن على الخط الذي يصل إلى الجهاز الآخر، '
                    'فتتصل مباشرةً اتصالاتٌ كانت تمر عبر الترحيل. يكفي تحديث الجهاز الموجود على '
                    'تلك الشبكة.',
                    'تعيين المنافذ على الموجّه: إذا كان الموجّه يدعم UPnP أو NAT-PMP أو PCP ولديه '
                    'عنوان عام، يفتح PasteFerry منفذًا عليه، فتتمكن الأجهزة الأخرى من الاتصال '
                    'مباشرةً حتى من الشبكات التي يصعب الوصول إليها.'],
        'fixes': ['لم تعد محاولات الاتصال المباشر تتوقف عن كل عنوان بعد 1.4 ثانية، وتُحدَّث منافذ '
                  'خطوط NAT لدى المشغّل قبل كل محاولة، فصارت تنجح المحاولات التي كانت تفشل بفارق '
                  'بسيط.',
                  'عندما كان الجهاز الآخر يستغرق أكثر من تسع ثوانٍ للموافقة على الترحيل الرسمي، '
                  'كان الترحيل يفشل دائمًا ولا يُعاد إلا بعد دقيقة؛ أصبح الانتظار الآن حتى 22 '
                  'ثانية.']},
 'de': {'changes': ['Mehr direkte Verbindungen: In Netzen mit mehreren Internetleitungen findet PasteFerry jetzt die Leitung, die zum anderen Gerät '
                    'führt, sodass bisher über das Relay laufende Verbindungen direkt zustande '
                    'kommen. Nur das Gerät in diesem Netz braucht das Update.',
                    'Portfreigabe am Router: Unterstützt der Router UPnP, NAT-PMP oder PCP und hat '
                    'er eine öffentliche Adresse, öffnet PasteFerry dort einen Port, sodass andere '
                    'Geräte auch aus schwer erreichbaren Netzen direkt verbinden können.'],
        'fixes': ['Direkte Verbindungsversuche geben eine Adresse nicht mehr nach 1,4 Sekunden '
                  'auf, und Ports auf Carrier-NAT-Leitungen werden vor jedem Versuch neu '
                  'ermittelt, sodass knapp gescheiterte Versuche jetzt gelingen.',
                  'Brauchte das andere Gerät länger als neun Sekunden, um das offizielle Relay '
                  'freizugeben, scheiterte das Relay immer und wurde erst nach einer Minute erneut '
                  'versucht; jetzt wird bis zu 22 Sekunden gewartet.']},
 'es': {'changes': ['Más conexiones directas: en redes con varias líneas de internet, PasteFerry ahora encuentra la línea que lleva al otro dispositivo, '
                    'y las conexiones que antes pasaban por retransmisión se conectan '
                    'directamente. Solo hace falta actualizar el dispositivo de esa red.',
                    'Asignación de puertos en el router: si el router admite UPnP, NAT-PMP o PCP y '
                    'tiene una dirección pública, PasteFerry abre un puerto en él para que otros '
                    'dispositivos se conecten directamente incluso desde redes difíciles de '
                    'alcanzar.'],
        'fixes': ['Los intentos de conexión directa ya no abandonan cada dirección tras 1,4 '
                  'segundos, y los puertos de las líneas con NAT de operador se renuevan antes de '
                  'cada intento, así que los intentos que fallaban por poco ahora se conectan.',
                  'Cuando el otro dispositivo tardaba más de nueve segundos en aprobar la '
                  'retransmisión oficial, esta siempre fallaba y no se reintentaba hasta un minuto '
                  'después; ahora espera hasta 22 segundos.']},
 'fr': {'changes': ['Plus de connexions directes : sur les réseaux à plusieurs lignes Internet, PasteFerry trouve désormais la ligne qui mène '
                    'à l’autre appareil, et les connexions qui passaient par le relais se font en '
                    'direct. Seul l’appareil de ce réseau doit être mis à jour.',
                    'Redirection de port sur le routeur : si le routeur prend en charge UPnP, '
                    'NAT-PMP ou PCP et dispose d’une adresse publique, PasteFerry y ouvre un port, '
                    'pour que les autres appareils se connectent en direct même depuis des réseaux '
                    'difficiles à joindre.'],
        'fixes': ['Les tentatives de connexion directe n’abandonnent plus chaque adresse au bout '
                  'de 1,4 seconde, et les ports des lignes en NAT d’opérateur sont actualisés '
                  'avant chaque tentative : les tentatives qui échouaient de peu aboutissent '
                  'désormais.',
                  'Lorsque l’autre appareil mettait plus de neuf secondes à autoriser le relais '
                  'officiel, celui-ci échouait toujours et n’était retenté qu’une minute plus tard '
                  '; l’attente va maintenant jusqu’à 22 secondes.']},
 'id': {'changes': ['Lebih banyak koneksi langsung: Di jaringan dengan beberapa jalur internet, PasteFerry kini menemukan jalur yang menuju '
                    'perangkat lain, sehingga koneksi yang dulu lewat relai kini tersambung '
                    'langsung. Hanya perangkat di jaringan itu yang perlu diperbarui.',
                    'Pemetaan port di router: Jika router mendukung UPnP, NAT-PMP, atau PCP dan '
                    'punya alamat publik, PasteFerry membuka port di sana, sehingga perangkat lain '
                    'bisa terhubung langsung bahkan dari jaringan yang sulit dijangkau.'],
        'fixes': ['Percobaan koneksi langsung tidak lagi menyerah pada setiap alamat setelah 1,4 '
                  'detik, dan port pada jalur NAT operator diperbarui sebelum setiap percobaan, '
                  'sehingga percobaan yang nyaris berhasil kini tersambung.',
                  'Saat perangkat lain butuh lebih dari sembilan detik untuk menyetujui relai '
                  'resmi, relai selalu gagal dan baru dicoba lagi semenit kemudian; kini menunggu '
                  'hingga 22 detik.']},
 'it': {'changes': ['Più connessioni dirette: sulle reti con più linee Internet, PasteFerry ora trova la linea che porta all’altro dispositivo, e le '
                    'connessioni che passavano tramite inoltro si collegano direttamente. Basta '
                    'aggiornare il dispositivo su quella rete.',
                    'Mappatura delle porte sul router: se il router supporta UPnP, NAT-PMP o PCP e '
                    'ha un indirizzo pubblico, PasteFerry vi apre una porta, così gli altri '
                    'dispositivi possono collegarsi direttamente anche da reti difficili da '
                    'raggiungere.'],
        'fixes': ['I tentativi di connessione diretta non rinunciano più a ogni indirizzo dopo 1,4 '
                  'secondi e le porte delle linee con NAT dell’operatore vengono aggiornate prima '
                  'di ogni tentativo: i tentativi che fallivano di poco ora riescono.',
                  'Quando l’altro dispositivo impiegava più di nove secondi ad approvare l’inoltro '
                  'ufficiale, l’inoltro falliva sempre e veniva ritentato solo dopo un minuto; ora '
                  'attende fino a 22 secondi.']},
 'ko': {'changes': ['원격 직접 연결 성공률 향상: 여러 인터넷 회선을 쓰는 네트워크에서 상대 기기로 이어지는 회선을 찾아, 그동안 중계를 거치던 '
                    '연결이 직접 연결됩니다. 해당 네트워크에 있는 기기만 업데이트하면 됩니다.',
                    '라우터 포트 매핑: 라우터가 UPnP, NAT-PMP 또는 PCP를 지원하고 공인 주소가 있으면 라우터에 포트를 열어, 연결하기 어려운 '
                    '네트워크에 있는 기기도 직접 연결할 수 있습니다.'],
        'fixes': ['직접 연결을 시도할 때 주소마다 1.4초 만에 포기하지 않으며, 통신사급 NAT 회선의 포트도 시도할 때마다 새로 가져옵니다. 아깝게 실패하던 '
                  '연결이 이제 연결됩니다.',
                  '상대 기기가 공식 중계를 승인하는 데 9초 넘게 걸리면 중계가 항상 실패하고 1분 뒤에야 다시 시도했습니다. 이제 최대 22초까지 '
                  '기다립니다.']},
 'pl': {'changes': ['Więcej połączeń bezpośrednich: w sieciach z kilkoma łączami internetowymi PasteFerry znajduje teraz łącze prowadzące do drugiego '
                    'urządzenia, więc połączenia, które szły przez przekaźnik, łączą się '
                    'bezpośrednio. Wystarczy zaktualizować urządzenie w tej sieci.',
                    'Przekierowanie portów na routerze: jeśli router obsługuje UPnP, NAT-PMP lub '
                    'PCP i ma adres publiczny, PasteFerry otwiera na nim port, dzięki czemu inne '
                    'urządzenia mogą łączyć się bezpośrednio nawet z trudno dostępnych sieci.'],
        'fixes': ['Próby połączenia bezpośredniego nie rezygnują już z adresu po 1,4 sekundy, a '
                  'porty na łączach z NAT operatora są odświeżane przed każdą próbą, więc próby, '
                  'które o włos się nie udawały, teraz się łączą.',
                  'Gdy drugie urządzenie potrzebowało ponad dziewięciu sekund na zatwierdzenie '
                  'oficjalnego przekaźnika, przekaźnik zawsze zawodził i był ponawiany dopiero po '
                  'minucie; teraz czeka do 22 sekund.']},
 'pt-BR': {'changes': ['Mais conexões diretas: em redes com várias linhas de internet, o PasteFerry agora encontra a linha que leva ao outro '
                       'dispositivo, e conexões que passavam por retransmissão se conectam '
                       'diretamente. Só o dispositivo nessa rede precisa da atualização.',
                       'Mapeamento de portas no roteador: quando o roteador oferece UPnP, NAT-PMP '
                       'ou PCP e tem um endereço público, o PasteFerry abre uma porta nele, para '
                       'que outros dispositivos se conectem diretamente mesmo de redes difíceis de '
                       'alcançar.'],
           'fixes': ['As tentativas de conexão direta não desistem mais de cada endereço após 1,4 '
                     'segundo, e as portas de linhas com NAT da operadora são renovadas antes de '
                     'cada tentativa, então tentativas que falhavam por pouco agora se conectam.',
                     'Quando o outro dispositivo levava mais de nove segundos para aprovar a '
                     'retransmissão oficial, ela sempre falhava e só era tentada de novo um minuto '
                     'depois; agora espera até 22 segundos.']},
 'ru': {'changes': ['Больше прямых подключений: в сетях с несколькими интернет-линиями PasteFerry теперь находит линию, ведущую к другому устройству, '
                    'и подключения, которые шли через ретрансляцию, устанавливаются напрямую. '
                    'Обновить нужно только устройство в такой сети.',
                    'Проброс портов на роутере: если роутер поддерживает UPnP, NAT-PMP или PCP и '
                    'имеет публичный адрес, PasteFerry открывает на нём порт, и другие устройства '
                    'могут подключаться напрямую даже из труднодоступных сетей.'],
        'fixes': ['Попытки прямого подключения больше не бросают адрес через 1,4 секунды, а порты '
                  'на линиях с операторским NAT обновляются перед каждой попыткой, поэтому '
                  'попытки, которые едва не удавались, теперь проходят.',
                  'Если другому устройству требовалось больше девяти секунд, чтобы одобрить '
                  'официальную ретрансляцию, она всегда завершалась неудачей и повторялась лишь '
                  'через минуту; теперь ожидание длится до 22 секунд.']},
 'tr': {'changes': ['Daha fazla doğrudan bağlantı: Birden fazla internet hattı olan ağlarda PasteFerry artık diğer cihaza giden hattı buluyor; eskiden '
                    'aktarma üzerinden giden bağlantılar doğrudan kuruluyor. Yalnızca o ağdaki '
                    'cihazın güncellenmesi yeterli.',
                    'Yönlendiricide port eşleme: Yönlendirici UPnP, NAT-PMP veya PCP destekliyor '
                    've genel bir adrese sahipse PasteFerry üzerinde bir port açar; böylece diğer '
                    'cihazlar ulaşılması zor ağlardan bile doğrudan bağlanabilir.'],
        'fixes': ['Doğrudan bağlantı denemeleri artık her adresten 1,4 saniye sonra vazgeçmiyor ve '
                  'operatör NAT hatlarındaki portlar her denemeden önce yenileniyor; kıl payı '
                  'başarısız olan denemeler artık bağlanıyor.',
                  'Diğer cihazın resmî aktarmayı onaylaması dokuz saniyeden uzun sürdüğünde '
                  'aktarma her zaman başarısız oluyor ve ancak bir dakika sonra yeniden '
                  'deneniyordu; artık 22 saniyeye kadar bekleniyor.']},
 'uk': {'changes': ['Більше прямих підключень: у мережах із кількома інтернет-лініями PasteFerry тепер знаходить лінію, що веде до іншого '
                    'пристрою, і підключення, які йшли через ретрансляцію, встановлюються напряму. '
                    'Оновити потрібно лише пристрій у такій мережі.',
                    'Переадресація портів на роутері: якщо роутер підтримує UPnP, NAT-PMP або PCP '
                    'і має публічну адресу, PasteFerry відкриває на ньому порт, і інші пристрої '
                    'можуть підключатися напряму навіть із важкодоступних мереж.'],
        'fixes': ['Спроби прямого підключення більше не кидають адресу через 1,4 секунди, а порти '
                  'на лініях з операторським NAT оновлюються перед кожною спробою, тож спроби, які '
                  'ледь не вдавалися, тепер проходять.',
                  'Якщо іншому пристрою потрібно було понад дев’ять секунд, щоб схвалити офіційну '
                  'ретрансляцію, вона завжди завершувалася невдачею й повторювалася лише за '
                  'хвилину; тепер очікування триває до 22 секунд.']},
 'vi': {'changes': ['Kết nối trực tiếp thành công hơn: Trên mạng có nhiều đường truyền internet, PasteFerry giờ tìm ra đường dẫn tới thiết bị kia, nên '
                    'các kết nối trước đây đi qua chuyển tiếp giờ kết nối trực tiếp. Chỉ cần cập '
                    'nhật thiết bị trong mạng đó.',
                    'Ánh xạ cổng trên bộ định tuyến: Khi bộ định tuyến hỗ trợ UPnP, NAT-PMP hoặc '
                    'PCP và có địa chỉ công khai, PasteFerry mở một cổng trên đó để các thiết bị '
                    'khác kết nối trực tiếp, kể cả từ những mạng khó kết nối.'],
        'fixes': ['Các lần thử kết nối trực tiếp không còn bỏ một địa chỉ sau 1,4 giây, và cổng '
                  'trên các đường truyền NAT của nhà mạng được làm mới trước mỗi lần thử, nên '
                  'những lần thử suýt thành công giờ đã kết nối được.',
                  'Khi thiết bị kia mất hơn chín giây để chấp thuận chuyển tiếp chính thức, chuyển '
                  'tiếp luôn thất bại và chỉ thử lại sau một phút; giờ sẽ chờ tới 22 giây.']}},
    "2.13.2": {'ar': {'changes': [],
        'fixes': ['عند فتح تطبيق سطح المكتب مجددًا بعد الخروج من علبة النظام، تبدأ خدمة الخلفية '
                  'تلقائيًا بدلًا من تكرار التحميل حتى النقر على إعادة التشغيل.']},
 'de': {'changes': [],
        'fixes': ['Beim erneuten Öffnen der Desktop-App nach dem Beenden über das '
                  'Infobereich-Symbol startet der Hintergrunddienst automatisch, statt bis zum '
                  'Klick auf Neustart wiederholt zu laden.']},
 'es': {'changes': [],
        'fixes': ['Al volver a abrir la aplicación de escritorio después de salir desde la bandeja '
                  'del sistema, el servicio en segundo plano se inicia automáticamente, sin '
                  'repetir la carga hasta pulsar Reiniciar.']},
 'fr': {'changes': [],
        'fixes': ['Après avoir quitté l’application de bureau depuis la zone de notification, sa '
                  'réouverture démarre automatiquement le service en arrière-plan, sans chargement '
                  'en boucle jusqu’au clic sur Redémarrer.']},
 'id': {'changes': [],
        'fixes': ['Saat aplikasi desktop dibuka kembali setelah keluar dari baki sistem, layanan '
                  'latar belakang kini dimulai otomatis, tanpa terus memuat hingga Mulai ulang '
                  'diklik.']},
 'it': {'changes': [],
        'fixes': ['Riaprendo l’app desktop dopo averla chiusa dall’area di notifica, il servizio '
                  'in background si avvia automaticamente senza ripetere il caricamento fino al '
                  'clic su Riavvia.']},
 'ko': {'changes': [],
        'fixes': ['트레이에서 종료한 데스크톱 앱을 다시 열면 백그라운드 서비스가 자동으로 시작됩니다. 다시 시작을 누를 때까지 로딩이 반복되던 문제를 '
                  '수정했습니다.']},
 'pl': {'changes': [],
        'fixes': ['Po ponownym otwarciu aplikacji po zamknięciu jej z zasobnika systemowego usługa '
                  'w tle uruchamia się automatycznie, zamiast wielokrotnie się ładować do '
                  'kliknięcia Uruchom ponownie.']},
 'pt-BR': {'changes': [],
           'fixes': ['Ao reabrir o aplicativo após sair pela bandeja do sistema, o serviço em '
                     'segundo plano inicia automaticamente, sem repetir o carregamento até clicar '
                     'em Reiniciar.']},
 'ru': {'changes': [],
        'fixes': ['При повторном открытии приложения после выхода через системный трей фоновая '
                  'служба запускается автоматически, без бесконечной загрузки до нажатия '
                  '«Перезапустить».']},
 'tr': {'changes': [],
        'fixes': ['Sistem tepsisinden kapatılan masaüstü uygulaması yeniden açıldığında arka plan '
                  'hizmeti artık otomatik başlar; Yeniden başlat tıklanana kadar yükleme '
                  'tekrarlanmaz.']},
 'uk': {'changes': [],
        'fixes': ['Після повторного відкриття застосунку після виходу через системний трей фонова '
                  'служба запускається автоматично, без повторного завантаження до натискання '
                  '«Перезапустити».']},
 'vi': {'changes': [],
        'fixes': ['Khi mở lại ứng dụng sau khi thoát từ khay hệ thống, dịch vụ nền tự khởi động, '
                  'không còn tải lặp lại cho đến khi nhấn Khởi động lại.']}},
    "2.13.1": {'ar': {'changes': ['حجم الواجهة: كبّر النصوص والأيقونات والمسافات أو صغّرها معًا من 90% إلى 150% '
                        'من الإعدادات > المظهر، أو باستخدام Ctrl (⌘ على Mac) مع = أو - أو 0. تتغير '
                        'النافذة الرئيسية ونافذة اللصق السريع معًا.'],
            'fixes': []},
     'de': {'changes': ['Oberflächengröße: Text, Symbole und Abstände gemeinsam von 90 % bis 150 % '
                        'vergrößern oder verkleinern – unter Einstellungen > Erscheinungsbild oder mit '
                        'Strg (⌘ auf dem Mac) und =, - oder 0. Hauptfenster und '
                        'Schnelleinfügen-Fenster ändern sich gemeinsam.'],
            'fixes': []},
     'es': {'changes': ['Tamaño de la interfaz: amplía o reduce a la vez el texto, los iconos y los '
                        'espacios, del 90 % al 150 %, en Configuración > Apariencia o con Ctrl (⌘ en '
                        'Mac) y =, - o 0. La ventana principal y la de pegado rápido cambian juntas.'],
            'fixes': []},
     'fr': {'changes': ['Taille de l’interface : agrandissez ou réduisez ensemble le texte, les icônes '
                        'et les espacements, de 90 % à 150 %, dans Réglages > Apparence ou avec Ctrl '
                        '(⌘ sur Mac) et =, - ou 0. La fenêtre principale et celle du collage rapide '
                        'changent ensemble.'],
            'fixes': []},
     'id': {'changes': ['Ukuran antarmuka: Perbesar atau perkecil teks, ikon, dan jarak sekaligus, '
                        'dari 90% hingga 150%, di Pengaturan > Tampilan atau dengan Ctrl (⌘ di Mac) '
                        'dan =, - atau 0. Jendela utama dan jendela tempel cepat berubah bersama.'],
            'fixes': []},
     'it': {'changes': ['Dimensione interfaccia: ingrandisci o riduci insieme testo, icone e '
                        'spaziature, dal 90% al 150%, in Impostazioni > Aspetto o con Ctrl (⌘ su Mac) '
                        'e =, - o 0. La finestra principale e quella di Incolla rapido cambiano '
                        'insieme.'],
            'fixes': []},
     'ko': {'changes': ['화면 크기: 설정 > 모양에서 글자, 아이콘, 여백을 90%부터 150%까지 함께 확대하거나 축소할 수 있습니다. Ctrl(Mac에서는 '
                        '⌘)과 =, -, 0으로도 바꿀 수 있습니다. 기본 창과 빠른 붙여넣기 창이 함께 바뀝니다.'],
            'fixes': []},
     'pl': {'changes': ['Rozmiar interfejsu: powiększaj lub pomniejszaj razem tekst, ikony i odstępy, '
                        'od 90% do 150%, w Ustawienia > Wygląd albo skrótem Ctrl (⌘ na Macu) z =, - '
                        'lub 0. Okno główne i okno szybkiego wklejania zmieniają się razem.'],
            'fixes': []},
     'pt-BR': {'changes': ['Tamanho da interface: aumente ou diminua juntos o texto, os ícones e os '
                           'espaçamentos, de 90% a 150%, em Configurações > Aparência ou com Ctrl (⌘ '
                           'no Mac) e =, - ou 0. A janela principal e a de colagem rápida mudam '
                           'juntas.'],
               'fixes': []},
     'ru': {'changes': ['Масштаб интерфейса: увеличивайте или уменьшайте текст, значки и отступы '
                        'вместе — от 90% до 150% — в «Настройки > Оформление» или сочетаниями Ctrl (⌘ '
                        'на Mac) с =, - или 0. Главное окно и окно быстрой вставки меняются вместе.'],
            'fixes': []},
     'tr': {'changes': ['Arayüz boyutu: Metni, simgeleri ve boşlukları birlikte %90 ile %150 arasında '
                        'büyütün veya küçültün; Ayarlar > Görünüm’den ya da Ctrl (Mac’te ⌘) ile =, - '
                        'veya 0 tuşlarıyla. Ana pencere ve hızlı yapıştır penceresi birlikte değişir.'],
            'fixes': []},
     'uk': {'changes': ['Масштаб інтерфейсу: збільшуйте або зменшуйте текст, значки й відступи разом — '
                        'від 90% до 150% — у «Налаштування > Оформлення» або сполученнями Ctrl (⌘ на '
                        'Mac) з =, - чи 0. Головне вікно й вікно швидкої вставки змінюються разом.'],
            'fixes': []},
     'vi': {'changes': ['Cỡ giao diện: Phóng to hoặc thu nhỏ cùng lúc chữ, biểu tượng và khoảng cách, '
                        'từ 90% đến 150%, trong Cài đặt > Giao diện hoặc bằng Ctrl (⌘ trên Mac) và =, '
                        '- hoặc 0. Cửa sổ chính và cửa sổ dán nhanh thay đổi cùng nhau.'],
            'fixes': []}},
    "2.13.0": {'ar': {'changes': ['اتصال مباشر عبر شبكات الجوال: يمكن الآن للأجهزة خلف شبكات المشغّلين التي '
                    'توزّع المنافذ بالتسلسل، كما في أجهزة Wi-Fi المحمولة وبيانات الجوال، أن تتصل '
                    'مباشرة بدل الاعتماد على الترحيل وحده. يكفي تحديث الجهاز الموجود على تلك '
                    'الشبكة.',
                    'اتصال مباشر عبر IPv6: عندما يملك الجهازان عناوين IPv6 عامة، يتصلان مباشرة عبر '
                    'IPv6 دون عبور أي NAT.'],
        'fixes': ['لم تعد اتصالات الترحيل تنقطع بعد ثوانٍ من ازدحام الشبكة، وهو ما كان يُبقي '
                  'الأجهزة على Wi-Fi المحمول عالقة عند «جارٍ الاتصال…» ويوقف نقل الملفات. يُمنح '
                  'الترحيل المتعطل الآن حتى 35 ثانية ليتعافى، ويسجّل التشخيص سبب انتهاء الترحيل.']},
 'de': {'changes': ['Direkte Verbindungen in Mobilfunknetzen: Geräte hinter Providernetzen, die '
                    'Ports der Reihe nach vergeben – typisch für mobile WLAN-Router und mobile '
                    'Daten –, verbinden sich jetzt direkt statt nur über das Relay. Aktualisiert '
                    'werden muss nur das Gerät in diesem Netz.',
                    'Direkte Verbindungen über IPv6: Haben beide Geräte öffentliche IPv6-Adressen, '
                    'verbinden sie sich direkt über IPv6, ohne NAT zu durchqueren.'],
        'fixes': ['Relay-Verbindungen brechen bei kurz überlastetem Netz nicht mehr nach wenigen '
                  'Sekunden ab; über mobile WLAN-Router blieben Geräte bisher bei „Verbinden…“ '
                  'hängen und Dateiübertragungen stoppten. Ein stockendes Relay hat jetzt bis zu '
                  '35 Sekunden Zeit, sich zu erholen, und die Diagnose hält fest, warum ein Relay '
                  'endete.']},
 'es': {'changes': ['Conexión directa en redes móviles: los dispositivos detrás de redes de '
                    'operador que asignan puertos de forma secuencial, habituales en el Wi-Fi '
                    'portátil y los datos móviles, ahora pueden conectarse directamente en lugar '
                    'de depender solo de la retransmisión. Solo hay que actualizar el dispositivo '
                    'que está en esa red.',
                    'Conexión directa por IPv6: cuando ambos dispositivos tienen direcciones IPv6 '
                    'públicas, se conectan directamente por IPv6 sin atravesar ningún NAT.'],
        'fixes': ['Las conexiones por retransmisión ya no se cortan tras unos segundos de '
                  'congestión de la red; con Wi-Fi portátil, los dispositivos se quedaban en '
                  '«Conectando…» y las transferencias de archivos se detenían. Una retransmisión '
                  'atascada ahora dispone de hasta 35 segundos para recuperarse, y el diagnóstico '
                  'registra por qué terminó.']},
 'fr': {'changes': ['Connexion directe sur les réseaux mobiles : les appareils derrière des '
                    "réseaux d'opérateur qui attribuent les ports dans l'ordre, courants avec le "
                    'Wi-Fi de poche et les données mobiles, se connectent désormais directement au '
                    "lieu de passer uniquement par le relais. Seul l'appareil sur ce réseau doit "
                    'être mis à jour.',
                    'Connexion directe en IPv6 : lorsque les deux appareils ont une adresse IPv6 '
                    'publique, ils se connectent directement en IPv6, sans traverser de NAT.'],
        'fixes': ['Les connexions par relais ne tombent plus après quelques secondes de congestion '
                  'du réseau ; avec un Wi-Fi de poche, les appareils restaient bloqués sur « '
                  "Connexion… » et les transferts de fichiers s'arrêtaient. Un relais bloqué "
                  'dispose désormais de 35 secondes pour se rétablir, et le diagnostic indique '
                  "pourquoi un relais s'est terminé."]},
 'id': {'changes': ['Koneksi langsung di jaringan seluler: Perangkat di balik jaringan operator '
                    'yang membagikan port secara berurutan, umum pada Wi-Fi portabel dan data '
                    'seluler, kini dapat terhubung langsung, tidak hanya lewat relai. Hanya '
                    'perangkat di jaringan tersebut yang perlu diperbarui.',
                    'Koneksi langsung lewat IPv6: Jika kedua perangkat memiliki alamat IPv6 '
                    'publik, keduanya terhubung langsung lewat IPv6 tanpa melewati NAT.'],
        'fixes': ['Koneksi lewat relai tidak lagi terputus setelah jaringan padat selama beberapa '
                  'detik; pada Wi-Fi portabel, perangkat sebelumnya tertahan di "Menghubungkan…" '
                  'dan transfer file terhenti. Relai yang tersendat kini diberi waktu hingga 35 '
                  'detik untuk pulih, dan diagnostik mencatat alasan relai berakhir.']},
 'it': {'changes': ['Connessione diretta sulle reti mobili: i dispositivi dietro reti di operatore '
                    'che assegnano le porte in sequenza, comuni con il Wi-Fi portatile e i dati '
                    'mobili, ora possono connettersi direttamente invece di passare solo per '
                    "l'inoltro. Basta aggiornare il dispositivo che si trova su quella rete.",
                    'Connessione diretta via IPv6: se entrambi i dispositivi hanno un indirizzo '
                    'IPv6 pubblico, si connettono direttamente via IPv6 senza attraversare alcun '
                    'NAT.'],
        'fixes': ['Le connessioni tramite inoltro non cadono più dopo pochi secondi di congestione '
                  'della rete; con il Wi-Fi portatile i dispositivi restavano fermi su '
                  '«Connessione…» e i trasferimenti di file si interrompevano. Un inoltro bloccato '
                  'ha ora fino a 35 secondi per riprendersi e la diagnostica registra il motivo '
                  'per cui è terminato.']},
 'ko': {'changes': ['모바일 네트워크에서도 직접 연결: 포켓 와이파이나 모바일 데이터처럼 포트를 순서대로 할당하는 통신사 네트워크에 있는 기기도 이제 중계에만 '
                    '의존하지 않고 직접 연결할 수 있습니다. 해당 네트워크에 있는 기기만 업데이트하면 됩니다.',
                    'IPv6 직접 연결: 두 기기 모두 공인 IPv6 주소가 있으면 NAT를 거치지 않고 IPv6로 직접 연결합니다.'],
        'fixes': ["네트워크가 몇 초 동안 혼잡해져도 중계 연결이 더 이상 끊기지 않습니다. 이전에는 포켓 와이파이에서 '연결 중…'에 머물며 파일 전송이 멈추곤 "
                  '했습니다. 이제 중계가 멈추면 최대 35초까지 복구를 기다리며, 중계가 끝난 이유를 진단에 기록합니다.']},
 'pl': {'changes': ['Bezpośrednie połączenia w sieciach komórkowych: urządzenia w sieciach '
                    'operatorów, które przydzielają porty po kolei – typowe dla mobilnych routerów '
                    'Wi-Fi i danych komórkowych – mogą teraz łączyć się bezpośrednio, a nie tylko '
                    'przez przekaźnik. Wystarczy zaktualizować urządzenie w tej sieci.',
                    'Bezpośrednie połączenia przez IPv6: gdy oba urządzenia mają publiczne adresy '
                    'IPv6, łączą się bezpośrednio przez IPv6, bez przechodzenia przez NAT.'],
        'fixes': ['Połączenia przez przekaźnik nie zrywają się już po kilku sekundach przeciążenia '
                  'sieci; przy mobilnym routerze Wi-Fi urządzenia zatrzymywały się na „Łączenie…”, '
                  'a przesyłanie plików stawało. Zablokowany przekaźnik ma teraz do 35 sekund na '
                  'powrót, a diagnostyka zapisuje, dlaczego się zakończył.']},
 'pt-BR': {'changes': ['Conexão direta em redes móveis: dispositivos atrás de redes de operadora '
                       'que atribuem portas em sequência, comuns em Wi-Fi portátil e dados móveis, '
                       'agora podem se conectar diretamente, em vez de depender só da '
                       'retransmissão. Basta atualizar o dispositivo que está nessa rede.',
                       'Conexão direta por IPv6: quando os dois dispositivos têm endereços IPv6 '
                       'públicos, eles se conectam diretamente por IPv6, sem atravessar NAT.'],
           'fixes': ['Conexões por retransmissão não caem mais após alguns segundos de '
                     'congestionamento da rede; no Wi-Fi portátil, os dispositivos ficavam parados '
                     'em "Conectando…" e as transferências de arquivos paravam. Uma retransmissão '
                     'travada agora tem até 35 segundos para se recuperar, e o diagnóstico '
                     'registra por que ela terminou.']},
 'ru': {'changes': ['Прямое подключение в мобильных сетях: устройства в сетях операторов, которые '
                    'выдают порты по порядку (это типично для карманных роутеров Wi-Fi и '
                    'мобильного интернета), теперь подключаются напрямую, а не только через '
                    'ретрансляцию. Обновить нужно только устройство в такой сети.',
                    'Прямое подключение по IPv6: если у обоих устройств есть публичные адреса '
                    'IPv6, они подключаются напрямую по IPv6, не проходя через NAT.'],
        'fixes': ['Подключения через ретрансляцию больше не обрываются после нескольких секунд '
                  'перегрузки сети; с карманным роутером Wi-Fi устройства раньше зависали на '
                  '«Подключение…», а передача файлов останавливалась. Теперь у зависшей '
                  'ретрансляции есть до 35 секунд на восстановление, а диагностика записывает, '
                  'почему она завершилась.']},
 'tr': {'changes': ['Mobil ağlarda doğrudan bağlantı: Taşınabilir Wi-Fi ve mobil veride sık '
                    'görülen, portları sırayla atayan operatör ağlarının arkasındaki cihazlar '
                    'artık yalnızca aktarmaya bağlı kalmadan doğrudan bağlanabiliyor. Yalnızca o '
                    'ağdaki cihazın güncellenmesi yeterli.',
                    'IPv6 ile doğrudan bağlantı: İki cihazın da genel IPv6 adresi varsa hiçbir '
                    "NAT'tan geçmeden IPv6 üzerinden doğrudan bağlanır."],
        'fixes': ['Aktarma bağlantıları, ağ birkaç saniye yoğunlaştığında artık kopmuyor; '
                  'taşınabilir Wi-Fi\'de cihazlar "Bağlanıyor…" durumunda kalıyor ve dosya '
                  'aktarımları duruyordu. Takılan bir aktarma artık toparlanmak için 35 saniyeye '
                  'kadar bekliyor ve tanılama, aktarmanın neden sona erdiğini kaydediyor.']},
 'uk': {'changes': ['Пряме підключення в мобільних мережах: пристрої в мережах операторів, які '
                    'видають порти по черзі (це типово для кишенькових роутерів Wi-Fi і мобільного '
                    'інтернету), тепер підключаються напряму, а не лише через ретрансляцію. '
                    'Оновити потрібно лише пристрій у такій мережі.',
                    'Пряме підключення через IPv6: якщо обидва пристрої мають публічні адреси '
                    'IPv6, вони підключаються напряму через IPv6, не проходячи через NAT.'],
        'fixes': ['Підключення через ретрансляцію більше не обриваються після кількох секунд '
                  'перевантаження мережі; з кишеньковим роутером Wi-Fi пристрої раніше зависали на '
                  '«Підключення…», а передавання файлів зупинялося. Тепер ретрансляція, що '
                  'зависла, має до 35 секунд на відновлення, а діагностика записує, чому вона '
                  'завершилася.']},
 'vi': {'changes': ['Kết nối trực tiếp trên mạng di động: Các thiết bị sau mạng nhà mạng cấp cổng '
                    'theo thứ tự, thường gặp với Wi-Fi bỏ túi và dữ liệu di động, nay có thể kết '
                    'nối trực tiếp thay vì chỉ qua chuyển tiếp. Chỉ cần cập nhật thiết bị ở trong '
                    'mạng đó.',
                    'Kết nối trực tiếp qua IPv6: Khi cả hai thiết bị đều có địa chỉ IPv6 công '
                    'cộng, chúng kết nối trực tiếp qua IPv6 mà không phải đi qua NAT.'],
        'fixes': ['Kết nối chuyển tiếp không còn bị ngắt sau vài giây mạng nghẽn; trước đây, trên '
                  'Wi-Fi bỏ túi, thiết bị bị kẹt ở "Đang kết nối…" và việc truyền tệp bị dừng. Nay '
                  'chuyển tiếp bị nghẽn có tối đa 35 giây để phục hồi, và phần chẩn đoán ghi lại '
                  'lý do chuyển tiếp kết thúc.']}},
    "2.12.2": {'ar': {'changes': ['مشاركة الملفات من لوحة Android وخدمات Finder والقائمة التقليدية في Windows؛ '
                    'في Windows 11 اختر إظهار المزيد من الخيارات. ثبّت قوائم Nautilus وDolphin من '
                    'الإعدادات > إرسال الملفات.',
                    'راجع الملفات واختر جهازًا مقترنًا واحدًا ثم أكّد الإرسال. تبقى الدفعات '
                    'المعلقة بعد إعادة فتح التطبيق، وتُحفظ المرفقات للتحويلات المتوقفة.',
                    'المشاركة بلغات متعددة: تتبع قوائم المشاركة لغة النظام وشاشات التأكيد لغة '
                    'التطبيق، مع دعم اللغات الـ18 كلها.'],
        'fixes': ['إصلاح اللصق السريع على Mac: لا يعني تسجيل المساعد أنه جاهز. ينتظر التطبيق '
                  'اتصاله، ويحدّ المحاولات التلقائية، ويعرض إصلاحًا يدويًا وتفاصيل الخطأ عند '
                  'الفشل.',
                  ('تُغلق أدوات تثبيت Windows التطبيق الجاري بصورة صحيحة بدل إخفاء نافذته وإلغاء الترقية. '
                   'تستمر إعادة التثبيت دون إغلاق مستكشف Windows حتى عند تحميل إضافة المشاركة.')]},
 'de': {'changes': ['Dateien über Androids Teilen-Menü, Finder-Dienste und das klassische '
                    'Windows-Kontextmenü senden (Weitere Optionen anzeigen unter Windows 11). '
                    'Nautilus- und Dolphin-Menüs unter Einstellungen > Dateien senden '
                    'installieren.',
                    'Geteilte Dateien prüfen, ein gekoppeltes Empfangsgerät wählen und das Senden '
                    'bestätigen. Ausstehende Stapel bleiben nach erneutem Öffnen erhalten, '
                    'importierte Anhänge für pausierte Übertragungen verfügbar.',
                    'Mehrsprachiges Teilen: Freigabemenüs folgen der Systemsprache, '
                    'Bestätigungsdialoge der App-Sprache. Alle 18 unterstützten Sprachen sind '
                    'abgedeckt.'],
        'fixes': ['Mac-Schnelleinfügen: Registrierte, nicht gestartete Helfer gelten nicht mehr '
                  'als bereit. Begrenzte automatische Wiederholungen, Sitzungsprüfung und manuelle '
                  'Reparatur mit Fehlerdetails.',
                  ('Windows-Installer beenden eine laufende App korrekt, statt ihr Fenster auszublenden und '
                   'das Upgrade abzubrechen. Auch bei geladenem Freigabe-Plugin bleibt Windows Explorer '
                   'während einer erneuten Installation geöffnet.')]},
 'es': {'changes': ['Envía archivos desde Compartir de Android, Servicios de Finder y el menú '
                    'clásico de Windows (Mostrar más opciones en Windows 11). Instala los menús de '
                    'Nautilus y Dolphin en Ajustes > Enviar archivos.',
                    'Revisa los archivos, elige un único dispositivo vinculado y confirma el '
                    'envío. Los lotes pendientes se conservan al reabrir la aplicación y los '
                    'adjuntos importados siguen disponibles para transferencias pausadas.',
                    'Compartir en varios idiomas: los menús siguen el idioma del sistema y las '
                    'pantallas de confirmación el de la aplicación, con los 18 idiomas '
                    'disponibles.'],
        'fixes': ['Pegado rápido en Mac: un auxiliar registrado que no arranca ya no se considera '
                  'listo. Se espera su sesión, se limitan los reintentos y se ofrece reparación '
                  'manual con detalles del error.',
                  ('El instalador de Windows cierra correctamente la aplicación abierta en lugar de ocultar '
                   'su ventana y cancelar la actualización. La reinstalación mantiene abierto el Explorador '
                   'de Windows aunque haya cargado la extensión para compartir.')]},
 'fr': {'changes': ['Envoyez depuis le partage Android, les Services du Finder et le menu '
                    'classique Windows (Afficher plus d’options sous Windows 11). Installez les '
                    'menus Nautilus et Dolphin dans Réglages > Envoi de fichiers.',
                    'Vérifiez les fichiers, choisissez un seul appareil jumelé et confirmez. Les '
                    'lots en attente restent après réouverture, et les pièces importées sont '
                    'conservées pour les transferts en pause.',
                    'Partage multilingue : les menus suivent la langue du système et les écrans de '
                    'confirmation celle de l’application, dans les 18 langues prises en charge.'],
        'fixes': ['Collage rapide sur Mac : un auxiliaire enregistré mais non démarré n’est plus '
                  'considéré comme prêt. Attente de sa session, tentatives limitées et réparation '
                  'manuelle avec détails de l’erreur.',
                  ('Le programme d’installation Windows ferme correctement l’application ouverte au lieu de '
                   'masquer sa fenêtre et d’annuler la mise à niveau. La réinstallation laisse aussi '
                   'l’Explorateur Windows ouvert lorsque l’extension de partage est chargée.')]},
 'id': {'changes': ['Kirim berkas dari lembar berbagi Android, Layanan Finder, dan menu klasik '
                    'Windows (Tampilkan opsi lainnya di Windows 11). Pasang menu Nautilus dan '
                    'Dolphin di Pengaturan > Kirim Berkas.',
                    'Periksa berkas, pilih satu perangkat yang dipasangkan, lalu konfirmasi. '
                    'Antrean tetap ada setelah aplikasi dibuka kembali, dan lampiran disimpan '
                    'untuk transfer yang dijeda.',
                    'Berbagi multibahasa: menu mengikuti bahasa sistem dan layar konfirmasi '
                    'mengikuti bahasa aplikasi, mencakup seluruh 18 bahasa yang didukung.'],
        'fixes': ['Tempel cepat Mac: pembantu yang terdaftar tetapi gagal dimulai tidak lagi '
                  'dianggap siap. Aplikasi menunggu sesi, membatasi percobaan otomatis, dan '
                  'menyediakan perbaikan manual beserta detail kesalahan.',
                  ('Pemasang Windows kini menutup aplikasi yang berjalan dengan benar, bukan menyembunyikan '
                   'jendelanya dan membatalkan pembaruan. Pemasangan ulang juga membiarkan Windows Explorer '
                   'tetap berjalan saat ekstensi berbagi dimuat.')]},
 'it': {'changes': ['Invia dal menu Condividi di Android, dai Servizi del Finder e dal menu '
                    'classico Windows (Mostra altre opzioni in Windows 11). Installa i menu '
                    'Nautilus e Dolphin in Impostazioni > Invio file.',
                    'Controlla i file, scegli un solo dispositivo abbinato e conferma. I lotti in '
                    'attesa restano dopo la riapertura e gli allegati importati vengono conservati '
                    'per i trasferimenti in pausa.',
                    'Condivisione multilingue: i menu seguono la lingua del sistema e le schermate '
                    'di conferma quella dell’app, in tutte le 18 lingue supportate.'],
        'fixes': ['Incolla rapido su Mac: un helper registrato che non si avvia non è più '
                  'considerato pronto. Attesa della sessione, tentativi limitati e riparazione '
                  'manuale con dettagli errore.',
                  ('Il programma di installazione Windows chiude correttamente l’app in esecuzione invece di '
                   'nasconderne la finestra e interrompere l’aggiornamento. La reinstallazione lascia aperto '
                   'Esplora file anche quando l’estensione di condivisione è caricata.')]},
 'ko': {'changes': ['Android 공유 패널, Finder 서비스, Windows 기본 오른쪽 클릭 메뉴에서 파일을 보냅니다. Windows 11은 더 많은 '
                    '옵션 표시를 선택합니다. Linux에서는 설정 > 파일 보내기에서 Nautilus와 Dolphin 메뉴를 설치합니다.',
                    '공유 파일을 확인하고 페어링된 받는 기기 한 대를 선택한 뒤 전송을 확인합니다. 앱을 다시 열어도 대기 목록이 유지되고 일시 중지한 전송의 '
                    '첨부 파일도 보관됩니다.',
                    '다국어 공유: 공유 메뉴는 시스템 언어를, 확인 화면은 앱 언어를 따르며 지원하는 18개 언어를 모두 제공합니다.'],
        'fixes': ['Mac 빠른 붙여넣기: 등록되었지만 시작하지 못한 도우미를 준비 완료로 간주하지 않습니다. 세션을 기다리고 자동 재시도를 제한하며 수동 복구와 '
                  '오류 세부 정보를 제공합니다.',
                  ('Windows 설치 프로그램이 실행 중인 앱을 올바르게 종료하므로 창만 숨겨져 업그레이드가 취소되지 않습니다. 공유 확장 기능이 로드되어 있어도 파일 탐색기를 '
                   '종료하지 않고 다시 설치할 수 있습니다.')]},
 'pl': {'changes': ['Wysyłaj z panelu udostępniania Androida, Usług Findera i klasycznego menu '
                    'Windows (Pokaż więcej opcji w Windows 11). Menu Nautilusa i Dolphina '
                    'zainstalujesz w Ustawienia > Wysyłanie plików.',
                    'Sprawdź pliki, wybierz jedno sparowane urządzenie i potwierdź. Oczekujące '
                    'partie pozostają po ponownym otwarciu aplikacji, a załączniki są zachowywane '
                    'dla wstrzymanych transferów.',
                    'Udostępnianie w wielu językach: menu używają języka systemu, a ekrany '
                    'potwierdzenia języka aplikacji. Obsługiwane jest wszystkich 18 języków.'],
        'fixes': ['Szybkie wklejanie na Macu: zarejestrowany, nieuruchomiony pomocnik nie jest już '
                  'uznawany za gotowy. Oczekiwanie na sesję, ograniczone próby i ręczna naprawa ze '
                  'szczegółami błędu.',
                  ('Instalator Windows prawidłowo zamyka uruchomioną aplikację zamiast ukrywać jej okno i '
                   'przerywać aktualizację. Ponowna instalacja pozostawia Eksplorator Windows uruchomiony '
                   'również po załadowaniu rozszerzenia udostępniania.')]},
 'pt-BR': {'changes': ['Envie pelo compartilhamento do Android, Serviços do Finder e menu clássico '
                       'do Windows (Mostrar mais opções no Windows 11). Instale os menus do '
                       'Nautilus e Dolphin em Configurações > Enviar arquivos.',
                       'Confira os arquivos, escolha um único dispositivo pareado e confirme. Os '
                       'lotes pendentes permanecem após reabrir o app e os anexos são mantidos '
                       'para transferências pausadas.',
                       'Compartilhamento multilíngue: os menus seguem o idioma do sistema e as '
                       'telas de confirmação o do aplicativo, com suporte aos 18 idiomas.'],
           'fixes': ['Colagem rápida no Mac: um auxiliar registrado que falha ao iniciar não é '
                     'mais considerado pronto. O app espera a sessão, limita as tentativas e '
                     'oferece reparo manual com detalhes do erro.',
                     ('O instalador do Windows agora fecha corretamente o aplicativo aberto, em vez de ocultar '
                      'a janela e cancelar a atualização. A reinstalação também mantém o Explorador de Arquivos '
                      'aberto quando a extensão de compartilhamento está carregada.')]},
 'ru': {'changes': ['Отправляйте через меню Android, Службы Finder и классическое меню Windows '
                    '(Показать дополнительные параметры в Windows 11). Меню Nautilus и Dolphin '
                    'устанавливаются в Настройки > Отправка файлов.',
                    'Проверьте файлы, выберите одно сопряжённое устройство и подтвердите отправку. '
                    'Очередь сохраняется при повторном открытии приложения, вложения остаются для '
                    'приостановленных передач.',
                    'Многоязычная отправка: меню используют язык системы, а экраны подтверждения — '
                    'язык приложения. Поддерживаются все 18 языков.'],
        'fixes': ['Быстрая вставка на Mac: зарегистрированный, но не запущенный помощник больше не '
                  'считается готовым. Ожидание сеанса, ограниченные повторы и ручное '
                  'восстановление со сведениями об ошибке.',
                  ('Установщик Windows корректно завершает работающую программу, а не скрывает её окно и '
                   'прерывает обновление. Повторная установка также не закрывает Проводник Windows, если в '
                   'нём загружено расширение отправки файлов.')]},
 'tr': {'changes': ['Android paylaşım paneli, Finder Servisleri ve Windows klasik menüsünden dosya '
                    'gönderin (Windows 11: Daha fazla seçenek göster). Nautilus ve Dolphin '
                    'menülerini Ayarlar > Dosya Gönder bölümünden kurun.',
                    'Dosyaları inceleyin, eşleştirilmiş bir alıcı seçin ve onaylayın. Uygulama '
                    'yeniden açıldığında bekleyen gruplar korunur; içe aktarılan ekler '
                    'duraklatılan aktarımlar için saklanır.',
                    'Çok dilli paylaşım: menüler sistem dilini, onay ekranları uygulama dilini '
                    'izler. Desteklenen 18 dilin tamamı kullanılabilir.'],
        'fixes': ['Mac hızlı yapıştırma: kayıtlı olup başlatılamayan yardımcı artık hazır '
                  'sayılmaz. Oturum beklenir, otomatik denemeler sınırlandırılır ve hata '
                  'ayrıntılarıyla manuel onarım sunulur.',
                  ('Windows yükleyicisi artık pencereyi gizleyip yükseltmeyi iptal etmek yerine çalışan '
                   'uygulamayı doğru biçimde kapatır. Paylaşım uzantısı yüklü olsa bile yeniden kurulum '
                   'sırasında Windows Gezgini açık kalır.')]},
 'uk': {'changes': ['Надсилайте через панель Android, Служби Finder і класичне меню Windows '
                    '(Показати додаткові параметри у Windows 11). Меню Nautilus і Dolphin '
                    'встановлюються в Налаштування > Надсилання файлів.',
                    'Перевірте файли, виберіть один спарений пристрій і підтвердьте. Черга '
                    'зберігається після повторного відкриття, вкладення залишаються для '
                    'призупинених передач.',
                    'Багатомовне надсилання: меню використовують мову системи, а екрани '
                    'підтвердження — мову програми. Підтримуються всі 18 мов.'],
        'fixes': ['Швидке вставлення на Mac: зареєстрований, але не запущений помічник більше не '
                  'вважається готовим. Очікування сеансу, обмежені повтори й ручне відновлення з '
                  'відомостями про помилку.',
                  ('Інсталятор Windows належно завершує запущену програму, а не приховує її вікно та '
                   'скасовує оновлення. Повторне встановлення також не закриває Провідник Windows, якщо в '
                   'ньому завантажено розширення надсилання файлів.')]},
 'vi': {'changes': ['Gửi từ bảng chia sẻ Android, Dịch vụ Finder và menu cổ điển Windows (Hiển thị '
                    'thêm tùy chọn trên Windows 11). Cài menu Nautilus và Dolphin trong Cài đặt > '
                    'Gửi tệp.',
                    'Kiểm tra tệp, chọn một thiết bị đã ghép đôi rồi xác nhận. Các lô đang chờ vẫn '
                    'còn khi mở lại ứng dụng; tệp đính kèm được giữ cho việc truyền đang tạm dừng.',
                    'Chia sẻ đa ngôn ngữ: menu theo ngôn ngữ hệ thống, màn hình xác nhận theo ngôn '
                    'ngữ ứng dụng, hỗ trợ đủ 18 ngôn ngữ.'],
        'fixes': ['Dán nhanh trên Mac: trình trợ giúp đã đăng ký nhưng không khởi động không còn '
                  'được coi là sẵn sàng. Chờ phiên kết nối, giới hạn thử lại và cung cấp sửa thủ '
                  'công cùng chi tiết lỗi.',
                  ('Trình cài đặt Windows nay đóng đúng ứng dụng đang chạy, thay vì ẩn cửa sổ và hủy nâng '
                   'cấp. Cài đặt lại vẫn giữ Windows Explorer hoạt động ngay cả khi đã tải tiện ích chia sẻ.')]}},
    "2.12.1": {'ar': {'changes': ['سبعة سمات مدمجة جديدة: اختر أسطوانات الجاز أو عصر الفضاء أو ممفيس أو مستقبل الألفية أو '
                    'الطباعة الأمريكية القديمة أو ألعاب البكسل أو سطح المكتب الكلاسيكي من الإعدادات > '
                    'المظهر. لكل سمة ألوان فاتحة وداكنة وخطوط عناوين وأشكال عناصر تحكم ورسومات زخرفية '
                    'متناسقة. تبقى السمتان الافتراضية وبكسل متاحتين، ويمكن نسخ أي سمة جديدة وتخصيصها.'],
        'fixes': []},
 'de': {'changes': ['Sieben neue integrierte Designs: Wähle Jazzplatten, Raumfahrtära, Memphis, Y2K-Zukunft, '
                    'Retro-Druck, Pixel-Arcade oder Retro-Desktop unter Einstellungen > Erscheinungsbild. '
                    'Jedes bietet helle und dunkle Farben, passende Überschriftenschriften, '
                    'Steuerelementformen und Illustrationen. Standard und Pixel bleiben verfügbar; neue '
                    'Designs lassen sich zum Anpassen kopieren.'],
        'fixes': []},
 'es': {'changes': ['Siete temas integrados nuevos: elige Discos de jazz, Era espacial, Memphis, Futuro Y2K, '
                    'Impresión retro, Arcade de píxeles o Escritorio retro en Ajustes > Apariencia. Cada uno '
                    'incluye colores claros y oscuros, tipografías de títulos, formas de controles e '
                    'ilustraciones a juego. Los temas Predeterminado y Píxel siguen disponibles; puedes '
                    'copiar cualquier tema nuevo para personalizarlo.'],
        'fixes': []},
 'fr': {'changes': ['Sept nouveaux thèmes intégrés : choisissez Disques de jazz, Ère spatiale, Memphis, '
                    'Futur Y2K, Impression rétro, Arcade pixel ou Bureau rétro dans Réglages > Apparence. '
                    'Chacun propose des couleurs claires et sombres, des polices de titres, des formes de '
                    'contrôles et des illustrations assorties. Les thèmes Par défaut et Pixel restent '
                    'disponibles ; copiez un nouveau thème pour le personnaliser.'],
        'fixes': []},
 'id': {'changes': ['Tujuh tema bawaan baru: pilih Rekaman Jazz, Era Antariksa, Memphis, Masa Depan Y2K, '
                    'Cetakan Retro Amerika, Arkade Piksel, atau Desktop Retro di Pengaturan > Tampilan. '
                    'Masing-masing memiliki warna terang dan gelap, font judul, bentuk kontrol, dan '
                    'ilustrasi yang serasi. Tema Default dan Piksel tetap tersedia; salin tema baru untuk '
                    'menyesuaikannya.'],
        'fixes': []},
 'it': {'changes': ['Sette nuovi temi integrati: scegli Dischi jazz, Era spaziale, Memphis, Futuro Y2K, '
                    'Stampa rétro, Arcade pixel o Desktop rétro in Impostazioni > Aspetto. Ognuno include '
                    'colori chiari e scuri, caratteri per i titoli, forme dei controlli e illustrazioni '
                    'coordinati. I temi Predefinito e Pixel restano disponibili; copia un nuovo tema per '
                    'personalizzarlo.'],
        'fixes': []},
 'ko': {'changes': ['새 기본 테마 7종: 설정 > 모양에서 재즈 레코드, 스페이스 에이지, 멤피스, Y2K 퓨처, 아메리칸 빈티지 인쇄, 픽셀 아케이드, 레트로 데스크톱을 '
                    '선택하세요. 각 테마는 밝고 어두운 색상, 어울리는 제목 글꼴, 컨트롤 모양과 장식 그림을 제공합니다. 기존 기본 및 픽셀 테마도 유지되며, 새 테마를 '
                    '복사해 원하는 대로 바꿀 수 있습니다.'],
        'fixes': []},
 'pl': {'changes': ['Siedem nowych wbudowanych motywów: wybierz Płyty jazzowe, Erę kosmiczną, Memphis, '
                    'Przyszłość Y2K, Druk retro, Pikselowe arcade lub Pulpit retro w Ustawienia > Wygląd. '
                    'Każdy ma jasne i ciemne kolory, dopasowane czcionki nagłówków, kształty kontrolek i '
                    'ilustracje. Motywy Domyślny i Pikselowy pozostają dostępne; skopiuj nowy motyw, aby go '
                    'dostosować.'],
        'fixes': []},
 'pt-BR': {'changes': ['Sete novos temas integrados: escolha Discos de jazz, Era espacial, Memphis, Futuro '
                       'Y2K, Impressão retrô, Arcade pixel ou Área de trabalho retrô em Configurações > '
                       'Aparência. Cada tema inclui cores claras e escuras, fontes de títulos, formas de '
                       'controles e ilustrações combinando. Os temas Padrão e Pixel continuam disponíveis; '
                       'copie um novo tema para personalizá-lo.'],
           'fixes': []},
 'ru': {'changes': ['Семь новых встроенных тем: выберите «Джазовые пластинки», «Космическая эра», «Мемфис», '
                    '«Будущее Y2K», «Винтажная печать», «Пиксельная аркада» или «Ретро-рабочий стол» в '
                    'разделе Настройки > Оформление. У каждой темы есть светлая и тёмная палитры, подходящие '
                    'шрифты заголовков, формы элементов и иллюстрации. Темы «Стандартная» и «Пиксельная» '
                    'сохранены; любую новую тему можно скопировать и изменить.'],
        'fixes': []},
 'tr': {'changes': ['Yedi yeni yerleşik tema: Ayarlar > Görünüm bölümünden Caz Plakları, Uzay Çağı, Memphis, '
                    'Y2K Geleceği, Retro Baskı, Piksel Atari veya Retro Masaüstü seçin. Her tema açık ve '
                    'koyu renkler, uyumlu başlık yazı tipleri, kontrol biçimleri ve süslemeler içerir. '
                    'Varsayılan ve Piksel temaları korunur; yeni bir temayı kopyalayıp '
                    'özelleştirebilirsiniz.'],
        'fixes': []},
 'uk': {'changes': ['Сім нових вбудованих тем: виберіть «Джазові платівки», «Космічна ера», «Мемфіс», '
                    '«Майбутнє Y2K», «Вінтажний друк», «Піксельна аркада» або «Ретро-стільниця» у '
                    'Налаштування > Вигляд. Кожна тема має світлу й темну палітри, відповідні шрифти '
                    'заголовків, форми елементів та ілюстрації. Теми «Типова» й «Піксельна» залишаються; '
                    'нові теми можна копіювати та змінювати.'],
        'fixes': []},
 'vi': {'changes': ['Bảy chủ đề tích hợp mới: chọn Đĩa nhạc jazz, Kỷ nguyên vũ trụ, Memphis, Tương lai Y2K, '
                    'In ấn cổ điển Mỹ, Arcade điểm ảnh hoặc Máy tính để bàn cổ điển trong Cài đặt > Giao '
                    'diện. Mỗi chủ đề có màu sáng và tối, phông tiêu đề, hình dạng điều khiển và hình trang '
                    'trí đồng bộ. Chủ đề Mặc định và Pixel vẫn được giữ; bạn có thể sao chép chủ đề mới để '
                    'tùy chỉnh.'],
        'fixes': []}},
    "2.12.0": {
        "ar": {
            "changes": [
                "نوصي جميع المستخدمين بالترقية إلى 2.12.0 لتسريع النقل المباشر للملفات بين أجهزة الكمبيوتر البعيدة. حدّث جهازَي الإرسال والاستقبال للاستفادة من التسريع. يظل إرسال الملفات واستقبالها مع الإصدارات الأقدم متاحًا.",
                "تسريع النقل المباشر عن بُعد: إذا استمر بطء النقل المباشر بين شبكتين مختلفتين، يجرّب PasteFerry اتصالات متوازية تلقائيًا ويحتفظ بها فقط إذا حسّنت السرعة. لا يلزم إعداد إضافي، ويعتمد التحسن الفعلي على الشبكة.",
                "سلامة النقل: يتم التحقق من كل كتلة متوازية وإعادة تجميع الكتل بالترتيب قبل التحقق المعتاد من الملف كاملًا. تحتفظ عمليات النقل المنقطعة بنقاط الاستئناف الحالية للملفات.",
            ],
            "fixes": [],
        },
        "de": {
            "changes": [
                "Update für alle empfohlen: Mit 2.12.0 werden Dateien direkt zwischen räumlich getrennten Computern schneller übertragen. Aktualisieren Sie beide Computer, um die Beschleunigung zu nutzen. Dateien lassen sich weiterhin mit älteren Versionen senden und empfangen.",
                "Schnellere direkte Fernübertragung: Bleibt eine direkte Dateiübertragung zwischen verschiedenen Netzwerken langsam, testet PasteFerry automatisch parallele Verbindungen und behält sie nur bei, wenn sie die Geschwindigkeit erhöhen. Zusätzliche Einstellungen sind nicht nötig; die tatsächliche Verbesserung hängt vom Netzwerk ab.",
                "Übertragungsintegrität: Parallel übertragene Blöcke werden geprüft und in der richtigen Reihenfolge zusammengesetzt, bevor wie bisher die gesamte Datei geprüft wird. Unterbrochene Übertragungen behalten ihre bisherigen Dateicheckpoints.",
            ],
            "fixes": [],
        },
        "es": {
            "changes": [
                "Actualización recomendada para todos: Instala 2.12.0 para acelerar la transferencia directa de archivos entre ordenadores remotos. Actualiza ambos ordenadores para activar la mejora. Se mantiene el envío y la recepción de archivos con versiones anteriores.",
                "Transferencias directas remotas más rápidas: Si una transferencia directa entre redes distintas sigue siendo lenta, PasteFerry prueba automáticamente conexiones en paralelo y solo las mantiene si mejoran la velocidad. No hace falta configurar nada más; la mejora real depende de la red.",
                "Integridad de la transferencia: Los bloques paralelos se verifican y se reensamblan en orden antes de verificar el archivo completo como hasta ahora. Las transferencias interrumpidas conservan sus puntos de reanudación.",
            ],
            "fixes": [],
        },
        "fr": {
            "changes": [
                "Mise à jour recommandée pour tous : passez à la version 2.12.0 pour accélérer les transferts directs de fichiers entre ordinateurs distants. Mettez les deux ordinateurs à jour pour activer cette amélioration. L’envoi et la réception avec les versions précédentes restent possibles.",
                "Transferts directs à distance plus rapides : lorsqu’un transfert direct entre des réseaux différents reste lent, PasteFerry essaie automatiquement des connexions parallèles et ne les conserve que si elles améliorent le débit. Aucun réglage supplémentaire n’est nécessaire ; le gain réel dépend du réseau.",
                "Intégrité des transferts : les blocs parallèles sont vérifiés et réassemblés dans l’ordre avant la vérification habituelle du fichier complet. Les transferts interrompus conservent leurs points de reprise existants.",
            ],
            "fixes": [],
        },
        "id": {
            "changes": [
                "Disarankan untuk semua pengguna: Perbarui ke 2.12.0 untuk mempercepat transfer file langsung antarkomputer jarak jauh. Perbarui kedua komputer untuk mengaktifkan peningkatan kecepatan. Pengiriman dan penerimaan file dengan versi lama tetap didukung.",
                "Transfer langsung jarak jauh lebih cepat: Jika transfer langsung antara jaringan berbeda terus lambat, PasteFerry otomatis mencoba koneksi paralel dan hanya mempertahankannya jika kecepatannya meningkat. Tidak perlu pengaturan tambahan; peningkatan sebenarnya bergantung pada jaringan.",
                "Integritas transfer: Blok paralel diverifikasi dan disusun kembali sesuai urutan sebelum seluruh file diverifikasi seperti biasa. Transfer yang terputus tetap menyimpan titik lanjut file yang sudah ada.",
            ],
            "fixes": [],
        },
        "it": {
            "changes": [
                "Aggiornamento consigliato a tutti: passa alla versione 2.12.0 per velocizzare il trasferimento diretto di file tra computer remoti. Aggiorna entrambi i computer per attivare il miglioramento. L’invio e la ricezione di file con le versioni precedenti restano disponibili.",
                "Trasferimenti diretti remoti più veloci: se un trasferimento diretto tra reti diverse rimane lento, PasteFerry prova automaticamente connessioni parallele e le mantiene solo se migliorano la velocità. Non occorrono altre impostazioni; il miglioramento effettivo dipende dalla rete.",
                "Integrità dei trasferimenti: i blocchi paralleli vengono verificati e ricomposti nell’ordine corretto prima della consueta verifica dell’intero file. I trasferimenti interrotti conservano i punti di ripresa dei file già registrati.",
            ],
            "fixes": [],
        },
        "ko": {
            "changes": [
                "모든 사용자에게 업데이트를 권장합니다. 2.12.0은 서로 떨어진 컴퓨터 간 직접 파일 전송 속도를 개선합니다. 전송하는 컴퓨터와 받는 컴퓨터를 모두 업데이트하면 속도 개선 기능을 사용할 수 있습니다. 이전 버전과도 계속 파일을 주고받을 수 있습니다.",
                "원격 직접 전송 속도 개선: 서로 다른 네트워크 간 직접 전송이 계속 느리면 PasteFerry가 자동으로 병렬 연결을 시도하고 실제 속도가 향상될 때만 유지합니다. 별도 설정은 필요하지 않으며, 실제 개선 폭은 네트워크에 따라 달라집니다.",
                "전송 무결성: 병렬 블록을 개별 검증하고 순서대로 재조립한 뒤 기존 방식으로 전체 파일을 검증합니다. 전송이 중단되어도 기존 파일 이어받기 지점이 유지됩니다.",
            ],
            "fixes": [],
        },
        "pl": {
            "changes": [
                "Aktualizacja zalecana wszystkim: zainstaluj wersję 2.12.0, aby przyspieszyć bezpośrednie przesyłanie plików między zdalnymi komputerami. Zaktualizuj oba komputery, aby włączyć przyspieszenie. Nadal można wysyłać i odbierać pliki ze starszymi wersjami.",
                "Szybsze bezpośrednie przesyłanie na odległość: gdy transfer bezpośredni między różnymi sieciami pozostaje wolny, PasteFerry automatycznie próbuje połączeń równoległych i zachowuje je tylko wtedy, gdy poprawiają szybkość. Dodatkowa konfiguracja nie jest potrzebna; rzeczywista poprawa zależy od sieci.",
                "Integralność transferu: bloki równoległe są sprawdzane i składane we właściwej kolejności przed dotychczasową weryfikacją całego pliku. Przerwane transfery zachowują istniejące punkty wznowienia plików.",
            ],
            "fixes": [],
        },
        "pt-BR": {
            "changes": [
                "Atualização recomendada para todos: instale a versão 2.12.0 para acelerar a transferência direta de arquivos entre computadores remotos. Atualize os dois computadores para ativar a melhoria. O envio e o recebimento de arquivos com versões anteriores continuam funcionando.",
                "Transferências diretas remotas mais rápidas: quando uma transferência direta entre redes diferentes continua lenta, o PasteFerry testa automaticamente conexões paralelas e só as mantém se melhorarem a velocidade. Não é necessário configurar nada; a melhoria real depende da rede.",
                "Integridade da transferência: os blocos paralelos são verificados e remontados na ordem correta antes da verificação habitual do arquivo completo. As transferências interrompidas mantêm os pontos de retomada dos arquivos já registrados.",
            ],
            "fixes": [],
        },
        "ru": {
            "changes": [
                "Обновление рекомендуется всем: установите версию 2.12.0 для ускорения прямой передачи файлов между удалёнными компьютерами. Чтобы включить ускорение, обновите оба компьютера. Отправка и получение файлов со старыми версиями по-прежнему работают.",
                "Ускорение прямой передачи между удалёнными компьютерами: если прямая передача между разными сетями остаётся медленной, PasteFerry автоматически пробует параллельные соединения и сохраняет их только при росте скорости. Дополнительная настройка не нужна; фактический прирост зависит от сети.",
                "Целостность передачи: параллельные блоки проверяются и собираются по порядку перед обычной проверкой всего файла. При прерывании передачи сохраняются существующие точки возобновления файлов.",
            ],
            "fixes": [],
        },
        "tr": {
            "changes": [
                "Tüm kullanıcılara güncelleme önerilir: Uzak bilgisayarlar arasında doğrudan dosya aktarımını hızlandırmak için 2.12.0 sürümüne geçin. Hızlandırmayı etkinleştirmek için her iki bilgisayarı da güncelleyin. Eski sürümlerle dosya gönderme ve alma çalışmaya devam eder.",
                "Daha hızlı uzak doğrudan aktarım: Farklı ağlar arasındaki doğrudan aktarım yavaş kalırsa PasteFerry otomatik olarak paralel bağlantıları dener ve yalnızca hızı artıran bağlantıları tutar. Ek ayar gerekmez; gerçek hız artışı ağınıza bağlıdır.",
                "Aktarım bütünlüğü: Paralel bloklar doğrulanıp sırayla birleştirildikten sonra dosyanın tamamı eskisi gibi doğrulanır. Kesilen aktarımlarda dosyaların mevcut devam noktaları korunur.",
            ],
            "fixes": [],
        },
        "uk": {
            "changes": [
                "Оновлення рекомендовано всім: установіть версію 2.12.0, щоб пришвидшити пряму передачу файлів між віддаленими комп’ютерами. Для ввімкнення прискорення оновіть обидва комп’ютери. Надсилання й отримання файлів зі старими версіями й надалі працюють.",
                "Швидша пряма передача між віддаленими комп’ютерами: якщо пряма передача між різними мережами залишається повільною, PasteFerry автоматично випробовує паралельні з’єднання й залишає їх лише тоді, коли швидкість зростає. Додаткові налаштування не потрібні; фактичне покращення залежить від мережі.",
                "Цілісність передачі: паралельні блоки перевіряються та збираються за порядком перед звичайною перевіркою всього файлу. Перервані передачі зберігають наявні точки відновлення файлів.",
            ],
            "fixes": [],
        },
        "vi": {
            "changes": [
                "Khuyến nghị tất cả người dùng cập nhật: Nâng cấp lên 2.12.0 để tăng tốc truyền tệp trực tiếp giữa các máy tính ở xa. Cập nhật cả máy gửi và máy nhận để bật tính năng tăng tốc. Bạn vẫn có thể gửi và nhận tệp với các phiên bản cũ.",
                "Truyền trực tiếp từ xa nhanh hơn: Khi truyền trực tiếp giữa các mạng khác nhau vẫn chậm, PasteFerry tự động thử các kết nối song song và chỉ giữ lại nếu chúng cải thiện tốc độ. Không cần thiết lập thêm; mức cải thiện thực tế phụ thuộc vào mạng.",
                "Tính toàn vẹn khi truyền: Các khối song song được xác minh và ghép lại đúng thứ tự trước khi toàn bộ tệp được xác minh như trước. Các lượt truyền bị gián đoạn vẫn giữ các điểm tiếp tục của tệp đã có.",
            ],
            "fixes": [],
        },
    },
}
