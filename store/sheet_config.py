"""The copy on each store frame, read by tools/store_frames.py and by the copy gates.

One file holds the words and the pixels: the compositor draws from CONFIG here, and
store-sheet/checks/price_gate.py reads the same CONFIG to check that no frame carries
a price or a free claim. The copy used to live in store/frames_copy.json, which the
gate could not read.

A change to a headline is a change here and a re-run. A change to the app is a
re-capture first: the compositor never runs the app.
"""

CONFIG = {
    "frames": {
        'en-US': [
            {
                "capture": 'reports',
                "pill": 'INVOICE MAKER',
                "lines": [[('Invoices At A Glance', False)]],
                "sub": 'Paid, overdue and outstanding',
            },
            {
                "capture": 'editor',
                "pill": 'INVOICE GENERATOR',
                "lines": [[('Create Invoices Fast', False)]],
                "sub": 'Client, items and tax in one form',
            },
            {
                "capture": 'detail',
                "pill": 'PDF INVOICE',
                "lines": [[('Share As PDF', False)]],
                "sub": 'Send it in a tap',
            },
            {
                "capture": 'clients',
                "pill": 'CLIENT LIST',
                "lines": [[('Keep Your Clients', False)]],
                "sub": 'Contacts and balances',
            },
            {
                "capture": 'settings',
                "pill": 'SETTINGS',
                "lines": [[('Set It Up Your Way', False)]],
                "sub": 'Currency, tax and PDF style',
            },
            {
                "capture": 'documents',
                "pill": 'DOCUMENTS',
                "lines": [[('Estimates And Receipts', False)]],
                "sub": 'Search all in one place',
            },
        ],
        'ar': [
            {
                "capture": 'reports',
                "pill": 'صانع الفواتير',
                "lines": [[('فواتيرك في نظرة', False)]],
                "sub": 'المدفوع والمتأخر والمستحق',
            },
            {
                "capture": 'editor',
                "pill": 'منشئ الفواتير',
                "lines": [[('أنشئ فاتورة بسرعة', False)]],
                "sub": 'العميل والبنود والضريبة في نموذج',
            },
            {
                "capture": 'detail',
                "pill": 'فاتورة PDF',
                "lines": [[('شارك الفاتورة PDF', False)]],
                "sub": 'أرسلها بلمسة',
            },
            {
                "capture": 'clients',
                "pill": 'قائمة العملاء',
                "lines": [[('عملاؤك في مكان واحد', False)]],
                "sub": 'جهات الاتصال والأرصدة',
            },
            {
                "capture": 'settings',
                "pill": 'الإعدادات',
                "lines": [[('اضبطه على طريقتك', False)]],
                "sub": 'العملة والضريبة وشكل PDF',
            },
            {
                "capture": 'documents',
                "pill": 'المستندات',
                "lines": [[('عروض أسعار وإيصالات', False)]],
                "sub": 'ابحث في كل شيء',
            },
        ],
        'de-DE': [
            {
                "capture": 'reports',
                "pill": 'RECHNUNG ERSTELLEN',
                "lines": [[('Rechnungen Im Überblick', False)]],
                "sub": 'Bezahlt, überfällig, offen',
            },
            {
                "capture": 'editor',
                "pill": 'RECHNUNGSPROGRAMM',
                "lines": [[('Rechnung In Sekunden', False)]],
                "sub": 'Kunde, Positionen und Steuer',
            },
            {
                "capture": 'detail',
                "pill": 'PDF-RECHNUNG',
                "lines": [[('Als PDF Teilen', False)]],
                "sub": 'Mit einem Tipp senden',
            },
            {
                "capture": 'clients',
                "pill": 'KUNDENLISTE',
                "lines": [[('Deine Kunden Griffbereit', False)]],
                "sub": 'Kontakte und Salden',
            },
            {
                "capture": 'settings',
                "pill": 'EINSTELLUNGEN',
                "lines": [[('So Wie Du Es Brauchst', False)]],
                "sub": 'Währung, Steuer und PDF-Stil',
            },
            {
                "capture": 'documents',
                "pill": 'DOKUMENTE',
                "lines": [[('Angebote Und Belege', False)]],
                "sub": 'Alles an einem Ort suchen',
            },
        ],
        'es-ES': [
            {
                "capture": 'reports',
                "pill": 'CREAR FACTURAS',
                "lines": [[('Tus Facturas De Un Vistazo', False)]],
                "sub": 'Pagadas, vencidas y pendientes',
            },
            {
                "capture": 'editor',
                "pill": 'GENERADOR DE FACTURAS',
                "lines": [[('Crea Facturas Rápido', False)]],
                "sub": 'Cliente, artículos e impuesto',
            },
            {
                "capture": 'detail',
                "pill": 'FACTURA PDF',
                "lines": [[('Compártela En PDF', False)]],
                "sub": 'Envíala con un toque',
            },
            {
                "capture": 'clients',
                "pill": 'LISTA DE CLIENTES',
                "lines": [[('Tus Clientes A Mano', False)]],
                "sub": 'Contactos y saldos',
            },
            {
                "capture": 'settings',
                "pill": 'AJUSTES',
                "lines": [[('A Tu Manera', False)]],
                "sub": 'Moneda, impuesto y estilo PDF',
            },
            {
                "capture": 'documents',
                "pill": 'DOCUMENTOS',
                "lines": [[('Presupuestos Y Recibos', False)]],
                "sub": 'Busca todo en un lugar',
            },
        ],
        'fr-FR': [
            {
                "capture": 'reports',
                "pill": 'CRÉER UNE FACTURE',
                "lines": [[('Tes Factures En Un Clin', False)]],
                "sub": 'Payées, en retard, en attente',
            },
            {
                "capture": 'editor',
                "pill": 'GÉNÉRATEUR DE FACTURES',
                "lines": [[('Crée Une Facture Vite', False)]],
                "sub": 'Client, articles et taxe',
            },
            {
                "capture": 'detail',
                "pill": 'FACTURE PDF',
                "lines": [[('Partage En PDF', False)]],
                "sub": 'Envoie-la en un geste',
            },
            {
                "capture": 'clients',
                "pill": 'LISTE DE CLIENTS',
                "lines": [[('Tes Clients À Portée', False)]],
                "sub": 'Contacts et soldes',
            },
            {
                "capture": 'settings',
                "pill": 'RÉGLAGES',
                "lines": [[('Comme Tu Veux', False)]],
                "sub": 'Devise, taxe et style PDF',
            },
            {
                "capture": 'documents',
                "pill": 'DOCUMENTS',
                "lines": [[('Devis Et Reçus', False)]],
                "sub": 'Cherche tout au même endroit',
            },
        ],
        'pt-BR': [
            {
                "capture": 'reports',
                "pill": 'CRIAR FATURAS',
                "lines": [[('Suas Faturas Num Relance', False)]],
                "sub": 'Pagas, vencidas e pendentes',
            },
            {
                "capture": 'editor',
                "pill": 'GERADOR DE FATURAS',
                "lines": [[('Crie Faturas Rápido', False)]],
                "sub": 'Cliente, itens e imposto',
            },
            {
                "capture": 'detail',
                "pill": 'FATURA EM PDF',
                "lines": [[('Compartilhe Em PDF', False)]],
                "sub": 'Envie com um toque',
            },
            {
                "capture": 'clients',
                "pill": 'LISTA DE CLIENTES',
                "lines": [[('Seus Clientes À Mão', False)]],
                "sub": 'Contatos e saldos',
            },
            {
                "capture": 'settings',
                "pill": 'AJUSTES',
                "lines": [[('Do Seu Jeito', False)]],
                "sub": 'Moeda, imposto e estilo PDF',
            },
            {
                "capture": 'documents',
                "pill": 'DOCUMENTOS',
                "lines": [[('Orçamentos E Recibos', False)]],
                "sub": 'Busque tudo em um lugar',
            },
        ],
        'tr-TR': [
            {
                "capture": 'reports',
                "pill": 'FATURA OLUŞTUR',
                "lines": [[('Faturalar Tek Bakışta', False)]],
                "sub": 'Ödenen, geciken, bekleyen',
            },
            {
                "capture": 'editor',
                "pill": 'FATURA PROGRAMI',
                "lines": [[('Hızlı Fatura Oluştur', False)]],
                "sub": 'Müşteri, kalem ve vergi tek formda',
            },
            {
                "capture": 'detail',
                "pill": 'PDF FATURA',
                "lines": [[('PDF Olarak Paylaş', False)]],
                "sub": 'Tek dokunuşla gönder',
            },
            {
                "capture": 'clients',
                "pill": 'MÜŞTERİ LİSTESİ',
                "lines": [[('Müşterilerin Elinin Altında', False)]],
                "sub": 'Kişiler ve bakiyeler',
            },
            {
                "capture": 'settings',
                "pill": 'AYARLAR',
                "lines": [[('Kendi Tarzında', False)]],
                "sub": 'Para birimi, vergi ve PDF stili',
            },
            {
                "capture": 'documents',
                "pill": 'BELGELER',
                "lines": [[('Teklif ve Makbuzlar', False)]],
                "sub": 'Hepsinde arama yap',
            },
        ],
    },
}


def as_frames():
    """The frame copy per locale, for a caller that wants only the words."""
    return CONFIG["frames"]
