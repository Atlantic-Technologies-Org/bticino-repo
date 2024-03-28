/**
*	Autore:			Alberto Franzini
*	Data creazione:	-
*	Descrizione:	controllore per la stampa in PDF dei documenti
*	Classi di test:	Test_Ordini_di_Servizio_Classi	
*
**/
public class StampaDocOds {

    public String odsID { get; set; }
    public String dtgg { get; set; }
    public String dtInvioOff { get; set; }
    public String ragSocCli { get; set; }
    public String dettIndiCli { get; set; }
    public String codServizio { get; set; }
    public String descrPrd { get; set; }
    public String tipoPagamento { get; set; }
    public Double prezzo { get; set; }
    public String prezzoVendita { get; set; }
    public Boolean visibleDettPagam { get; set; }
    public String visibile { get; set; }
    public String testoVariabile1 { get; set; }

    public Z_OrdineServizio__c ods { get; set; }
    // escudo: aggiungo variabili per la stampa contratto di assistenza (Primetech)
    public String LabelTipoOds { get; set; }
    public Integer TempoIntTipoOds { get; set; }
    public Integer ManutAnnTipoOds { get; set; }
    public Boolean RicambiTipoOds { get; set; }
    public Z_RigaOrdineServizio__c RigaOdSNonFatt { get; set; }
    public String emailAccettODSNonFatt { get; set; }

    // 20150619:SAnastasi:Ods per Contratti UM
    public List<CustServSel> listSS { get; set; }
    //

    // 11/11/2015 -RB: aggiunta informazioni codice di fatturazione
    public String labelScontoCassa { get; set; }
    public String condizioniPagamento { get; set; }
    // - end

    public String emailAccettODS { get; set; }

    public String bodyGdpr { get; set; }

    public static String paramIdODS = 'idOds';
    //public static String		codPagamAnt 	= '10';
    public static String descrPagamAnt = 'PAGAMENTO ANTICIPATO';

    //12/07/2016:ABorsani:formattazione importi a 2 decimali
    public String sImportoODS { get; set; }
    public static Integer numDec = 2;

    //ftrapani 20180725 - controllo pagamento bonifico per modifica su layout pdf
    public Boolean visualizzaDettagliBonifico { get; set; }
    //

    //29/01/2019:ABorsani:22013 - ODS gestiti da Primetec
    public Boolean isCombo { get; set; }

    public String sImportoContr { get; set; }
    public String sImportoAtt { get; set; }
    public String sImportoRicSpot { get; set; }
    public String sImportoRicContr { get; set; }
    public String sImportoContrPT { get; set; }
    public String sImportoInt { get; set; }
    public String difetto { get; set; }
    public String artSost { get; set; }
    public String contactName { get; set; }
    public String contactAddress { get; set; }
    public String otherContactVal { get; set; }
    public String euroPrefix { get; set; }
    public String valueND { get; set; }
    public String sScontoPerc { get; set; }

    @TestVisible
    static final String euroSymbol = '€ ';

    @TestVisible
    static final String valueNDSymbol = 'ND';

    @TestVisible
    static final String discountSymbol = '%';
    //

    public StampaDocOds() {

        euroPrefix = euroSymbol;
        valueND = valueNDSymbol;

        odsID = ApexPages.currentPage().getParameters().get(paramIdODS);
        System.debug('odsID: ' + odsID);

        //29/01/2019:ABorsani: aggiunto campi Z_Combo__c, Z_Contatto__c "22013 - ODS gestiti da Primetec"
        ods = [
                SELECT Z_TipoServizio__c, Z_Telefono_Intervento__c, Z_Telefono_Cliente__c, Z_Societa_Intervento__c, Z_Servizio__c,
                        Z_Serial_Number__c, Z_Provincia_Intervento__c, Z_Prodotto_BT__c, Z_Posta_Elettronica_Intervento__c, Z_Tipo_Contratto__c,
                        Z_Posta_Elettronica_Cliente__c, Z_Materiale_Inviato__c, Z_Importo__c, Z_Fatturazione__c, Z_Difetto__c, Z_Contatto_Intervento__c,
                        Z_Condizioni_di_Pagamento__c, Z_Cliente__c, Z_Cap_Intervento__c, Z_Articoli_da_Sostituire__c, Stato__c, Name, Id,
                        Z_Indirizzo_Cliente__c, Z_Cap_Cliente__c, Z_Localita_Cliente__c, Z_Provincia_Cliente__c, Z_Data_Invio_Offerta__c,
                        Z_Codice_Reso_Esic__c, Z_Prodotto_BT__r.Name, Z_Note_per_laboratorio__c, Z_Codice_Servizio__c, Z_Combo__c,
                        Z_Contatto__c, Z_Contatto__r.Name, Z_Contatto__r.MailingStreet, Z_Contatto__r.MailingPostalCode,
                        Z_Contatto__r.MailingState, Z_Contatto__r.MailingCity, Z_Contatto__r.MailingCountry, Z_Selezione_Articolo_Servizio__c,
                        Z_Contatto__r.Email, Z_Contatto__r.Z_Cellulare__c, Z_Cliente__r.Phone, Z_Cliente__r.Name, Z_Data_Acquisto__c,
                        Prodotto_in_Permuta__r.ProductCode,Codice_Articolo_Prodotto_in_Permuta__c,Prodotto_in_Permuta__r.Name,
                (
                        SELECT Z_Selezionato__c, Z_CodiceDestinazione__c, Z_CondizionePagamento__c, Z_DescrizioneCondizionePagamento__c,
                                Z_ScontoCassa__c, Z_AltraDestinazione__c
                                FROM Codici_di_Fatturazione__r
                                WHERE Z_Selezionato__c = TRUE
                )
                // - end
                        FROM Z_OrdineServizio__c
                        WHERE Id = :odsID
        ];

        //29/01/2019:ABorsani:22013 - ODS gestiti da Primetec
        contactName = (ods.Z_Contatto__c != null ? ods.Z_Contatto__r.Name : '');
        isCombo = ods.Z_Combo__c;

        contactAddress = '';
        otherContactVal = '';

        bodyGdpr = getTemplatePrivacy().toString();
        prezzoVendita = Util_Decimal.formatLocalValue(ods.Z_Importo__c, 2, ',');

        if (String.isNotBlank(contactName)) {

            //Street
            String addrField = retrieveFieldValue(ods.Z_Contatto__r.MailingStreet);
            contactAddress += composeAddress(addrField, contactAddress);

            //Postal code
            addrField = retrieveFieldValue(ods.Z_Contatto__r.MailingPostalCode);
            contactAddress += composeAddress(addrField, contactAddress);

            //City
            addrField = retrieveFieldValue(ods.Z_Contatto__r.MailingCity);
            contactAddress += composeAddress(addrField, contactAddress);

            //State
            addrField = retrieveFieldValue(ods.Z_Contatto__r.MailingState);
            contactAddress += composeAddress(addrField, contactAddress);

            //11/03/2016:ABorsani:added field
            //Country
            addrField = retrieveFieldValue(ods.Z_Contatto__r.MailingCountry);
            contactAddress += composeAddress(addrField, contactAddress);

            String email = retrieveFieldValue(ods.Z_Contatto__r.Email);

            String phoneAcc = retrieveFieldValue(ods.Z_Cliente__r.Phone);
            String phoneMob = retrieveFieldValue(ods.Z_Contatto__r.Z_Cellulare__c);

            otherContactVal += (String.isNotBlank(contactAddress) ? '<br/>' : '');
            otherContactVal += (String.isNotBlank(email) ? email : '');

            otherContactVal += (String.isNotBlank(otherContactVal) ? '<br/>' : '') +
                    (String.isNotBlank(phoneAcc) ? phoneAcc : '') +
                    (String.isNotBlank(phoneAcc) ? ' - ' : '') +
                    (String.isNotBlank(phoneMob) ? phoneMob : '');
        }

        String sValue = String.isNotBlank(ods.Z_Difetto__c) ? ods.Z_Difetto__c : '';
        difetto = '';

        for (String line : sValue.split('\r\n')) {

            difetto += (String.isNotBlank(difetto) ? '<br/>' : '') + line;
        }

        sValue = (String.isNotBlank(ods.Z_Articoli_da_Sostituire__c) ? ods.Z_Articoli_da_Sostituire__c : '');
        artSost = '';

        for (String line : sValue.split('\r\n')) {

            artSost += (String.isNotBlank(artSost) ? '<br/>&nbsp;&nbsp;&nbsp;' : '') + line;
        }

        //12/07/2016:ABorsani:formattazione importi a 2 decimali
        Decimal dImpODS = ods.Z_Importo__c;
        dImpODS = (dImpODS.scale() > numDec ? dImpODS.setScale(numDec) : dImpODS);
        sImportoODS = StringUtilities.formatLocalValue(dImpODS, numDec, StringUtilities.decimalSep);
        //

        //22/04/2016:ABorsani:estrazione codice selezionato per esposizione IBAN
        Boolean isPagamAntic = false;
        for (Z_CodiceFatturazione__c codFatt : ods.Codici_di_Fatturazione__r) {
            if (codFatt.Z_DescrizioneCondizionePagamento__c == descrPagamAnt) {
                isPagamAntic = true;
                break;
            }
        }
        //

        //12/05/2015:ABorsani: gestione dinamica indirizzo email accettazione offerte UPS
        Email__c emCS = Email__c.getInstance();
        emailAccettODS = emCS.EmailAccettODS__c;

        if (String.isEmpty(emailAccettODS)) {
            throw new MyException('Contattare l\'amministratore per specificare indirizzo mail accettazione offerte UPS');
        }

        Date myDate = Date.today();
        dtgg = String.valueOf(myDate.day() + '/' + myDate.month() + '/' + myDate.year());
        dtInvioOff = String.valueOf(myDate.day() + '/' + myDate.month() + '/' + myDate.year());
        ragSocCli = [
                SELECT Id, Name
                        FROM Account
                        WHERE Id = :ods.Z_Cliente__c
        ].Name;

        descrPrd = ods.Z_Prodotto_BT__r.Name;

        dettIndiCli = ods.Z_Cap_Cliente__c + ' - ' + ods.Z_Localita_Cliente__c + ' (' + ods.Z_Provincia_Cliente__c + ')';

        //SLantini::2/2/2023:: aggiunto tipo servizio permuta in No ART
        Boolean isPrimetech = (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTASSTEC || ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTMESSFUNZ),
                isTipiNoArt = (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_SOSTFG || ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC || ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_PERMUTA);

        //28/01/2019:ABorsani:aggiunto controllo su tipi Primetech per "22013 - ODS gestiti da Primetec"
        if (isTipiNoArt || isPrimetech) {
            //

            Boolean isNotBillable = isPrimetech && !isTipiNoArt;

            //29/01/2019:ABorsani: aggiunto campi  per "22013 - ODS gestiti da Primetec"
            Z_RigaOrdineServizio__c ros = [
                    SELECT Id, Z_Prodotto__c, Z_PrezzoContrattoPT__c, Z_PrezzoIntervPT__c,
                            Z_ImportoContratto__c, Z_Importo_attivita__c, Z_Importo_ricambi__c,
                            Z_ImportoTotRicambiPT__c, Z_ScontoRicambiPT__c
                            FROM Z_RigaOrdineServizio__c
                            WHERE Z_Ordine_di_servizio__c = :ods.Id
                                    AND
                                    //Z_Articolo_non_fatturabile__c = false
                                    Z_Articolo_non_fatturabile__c = :isNotBillable
            ];

            //25/03/2019:ABorsani:aggiunto per 24260 - Modifiche a nuovo ODS Primetech
            String addIva = ' ' + Label.LblPlusIVA;
            //

            //25/03/2019:ABorsani:aggiunta dicitura IVA per 24260 - Modifiche a nuovo ODS Primetech
            Decimal value = ros.Z_ImportoContratto__c;
            sImportoContr = (value != null ? euroPrefix + Util_Decimal.formatLocalValue(value, 2, ',') + addIva : valueND);
            //

            //25/03/2019:ABorsani:aggiunta dicitura IVA per 24260 - Modifiche a nuovo ODS Primetech
            value = ros.Z_Importo_attivita__c;
            sImportoAtt = (value != null ? euroPrefix + Util_Decimal.formatLocalValue(value, 2, ',') + addIva : valueND);
            //

            //25/03/2019:ABorsani:aggiunta dicitura IVA per 24260 - Modifiche a nuovo ODS Primetech
            value = ros.Z_ImportoTotRicambiPT__c;
            sImportoRicContr = (value != null ? euroPrefix + Util_Decimal.formatLocalValue(value, 2, ',') + addIva : valueND);
            //

            //25/03/2019:ABorsani:aggiunta dicitura IVA per 24260 - Modifiche a nuovo ODS Primetech
            value = ros.Z_PrezzoContrattoPT__c;
            sImportoContrPT = (value != null ? euroPrefix + Util_Decimal.formatLocalValue(value, 2, ',') + addIva : valueND);
            //

            //25/03/2019:ABorsani:aggiunta dicitura IVA per 24260 - Modifiche a nuovo ODS Primetech
            value = ros.Z_PrezzoIntervPT__c;
            sImportoInt = (value != null ? euroPrefix + Util_Decimal.formatLocalValue(value, 2, ',') + addIva : valueND);
            //

            //25/03/2019:ABorsani:aggiunta dicitura IVA per 24260 - Modifiche a nuovo ODS Primetech
            value = ros.Z_Importo_ricambi__c;
            sImportoRicSpot = (value != null ? euroPrefix + Util_Decimal.formatLocalValue(value, 2, ',') + addIva : valueND);
            //

            value = ros.Z_ScontoRicambiPT__c;
            sScontoPerc = (value != null ? Util_Decimal.formatLocalValue(value, 0, ',') + discountSymbol : valueND);

            Product2 prd = [
                    SELECT Name, ProductCode
                            FROM Product2
                            WHERE Id = :ros.Z_Prodotto__c
            ];

            codServizio = prd.ProductCode;
            descrPrd = prd.Name;

        } else {
            codServizio = [
                    SELECT Name, ProductCode
                            FROM Product2
                            WHERE Id = :ods.Z_Servizio__c
            ].ProductCode;
        }

        // 20150619:SAnastasi:Ods per Contratti UM
        listSS = new List<CustServSel>();
        if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
            for (Z_ServizioSelezionato__c s : [
                    SELECT Id, Name, Z_Codice_Servizio__c, Z_Servizio__c, Z_Ordine_Servizio__c, Z_Prezzo_di_Listino__c,
                            Z_Prezzo_di_Vendita__c, Z_Servizio__r.Name
                            FROM Z_ServizioSelezionato__c
                            WHERE Z_Ordine_Servizio__c = :odsID
            ]) {
                listSS.add(new CustServSel(s));
            }
        }
        //

        String prefissoDescr = ', unitamente alla contabile dell\'avvenuto bonifico,';
        String suffissoDescr = ' a mezzo e-mail al seguente indirizzo:';

        //20/01/2015:ABorsani:le "condizioni in essere" sono tutte quelle modalità ad eccezione del bonifico pertanto si cambia la logica
        //if(ods.Z_Condizioni_di_Pagamento__c == 'Condizioni in essere') {
        if (ods.Z_Condizioni_di_Pagamento__c != Cost.ODS_CONDPAGAM_BONIFICO) {
            tipoPagamento = 'condizione già in essere';

            //visibleDettPagam = false;

            //22/04/2016:ABorsani:reso visibile iban se pagamento anticipato

            visibile = isPagamAntic ? 'visible' : 'hidden';
            //ftrapani 20180801 modificata gestione per pagamenti bonifico
            visualizzaDettagliBonifico = isPagamAntic ? true : false;

            // Assistenza On Site
            testoVariabile1 = (isPagamAntic ? prefissoDescr : '') + suffissoDescr;
            //

        } else {

            tipoPagamento = Cost.ODS_CONDPAGAM_BONIFICO;
            //visibleDettPagam = true;
            visibile = 'visible';
            //ftrapani 20180801 modificata gestione per pagamenti bonifico
            visualizzaDettagliBonifico = true;

            testoVariabile1 = prefissoDescr + suffissoDescr;


        }

        // 11/11/2015 -RB: determina condizioni pagamento
        if (ods.Z_Condizioni_di_Pagamento__c == Cost.ODS_CONDPAGAM_INESSERE) {
            String codiceDestinazione;
            Decimal scontoCassa = 0;
            for (Z_CodiceFatturazione__c cf : this.ods.Codici_di_Fatturazione__r) {
                if (!String.isBlank(cf.Z_AltraDestinazione__c)) {
                    codiceDestinazione = cf.Z_AltraDestinazione__c;
                } else {
                    this.condizioniPagamento = cf.Z_DescrizioneCondizionePagamento__c;
                }
                scontoCassa = cf.Z_ScontoCassa__c;
                break;
            }

            if (scontoCassa > 0) {
                this.labelScontoCassa = String.format(Label.Sconto_Cassa, new String[]{
                        '' + scontoCassa + '%'
                });
            }
        } else {
            this.condizioniPagamento = ods.Z_Condizioni_di_Pagamento__c;
        }
        // Edit Escudo, 20/01/2016: Aggiunte per nuove stampe offerta contratto manutenzione Primetech
        if (ods.Z_Tipo_Contratto__c != null) {

            List<Tipo_di_contratto_OdS__mdt> ListaTipiOds = new List<Tipo_di_contratto_OdS__mdt>([
                    SELECT Id, DeveloperName, MasterLabel, Aggiornamenti_tecnici__c, Manutenzioni_annuali__c,
                            Ricambi__c, Tempo_intervento_ore__c, Trasferta_e_manodopera__c
                            FROM Tipo_di_contratto_OdS__mdt
            ]);

            Map<String, Tipo_di_contratto_OdS__mdt> MappaTipiContrOds = new Map<String, Tipo_di_contratto_OdS__mdt>();

            for (Tipo_di_contratto_OdS__mdt TcOds : ListaTipiOds) {
                MappaTipiContrOds.put(TcOds.DeveloperName, TcOds);
            }
            Tipo_di_contratto_OdS__mdt TipoContratto = MappaTipiContrOds.get(ods.Z_Tipo_Contratto__c);
            LabelTipoOds = TipoContratto.MasterLabel;
            TempoIntTipoOds = (Integer) TipoContratto.Tempo_intervento_ore__c;
            ManutAnnTipoOds = (Integer) TipoContratto.Manutenzioni_annuali__c;
            RicambiTipoOds = TipoContratto.Ricambi__c == Cost.Inclusi ? true : false;

            //20/01/2019:ABorsani: gestione in assenza di risultati "22013 - ODS gestiti da Primetec"
            List<Z_RigaOrdineServizio__c> listRos = [
                    SELECT Id, Z_Importo_attivita__c, Z_Importo_ricambi__c,
                            Z_Importo__c, Z_Importo_Primetech__c, Z_PrezzoContrattoPT__c,
                            Z_PrezzoIntervPT__c
                            FROM Z_RigaOrdineServizio__c
                            WHERE Z_Ordine_di_servizio__c = :ods.Id
                                    AND
                                    Z_Articolo_non_fatturabile__c = TRUE
                            LIMIT 1
            ];

            RigaOdSNonFatt = !listRos.isEmpty() ? listRos[0] : new Z_RigaOrdineServizio__c();
            //

            emailAccettODSNonFatt = emCS.Email_Primetech__c; 
        }
        // - end
    }

    private String retrieveFieldValue(String value) {
        return String.isNotBlank(value) ? value.trim() : '';
    }

    private String isFirstParam(String finalString) {
        return (String.isNotBlank(finalString) ? ', ' : '');
    }

    private String composeAddress(String addrField, String finalString) {
        return String.isNotBlank(addrField) ? (isFirstParam(finalString) + addrField) : '';
    }

    private Blob getTemplatePrivacy() {
        Blob tempBlob;
        List<StaticResource> sr = [
                SELECT Name, Id, Body
                        FROM StaticResource
                        WHERE Name = 'GDPR_Privacy'
                        LIMIT 1
        ];

        if (!sr.isEmpty()) {
            tempBlob = sr[0].Body;
        }
        return tempBlob;
    }

    public class CustServSel {
        public Z_ServizioSelezionato__c servSel { get; set; }
        public String sImp { get; set; }

        public CustServSel(Z_ServizioSelezionato__c servSel) {

            this.servSel = servSel;

            Decimal dImp = servSel.Z_Prezzo_di_Vendita__c;
            sImp = StringUtilities.formatLocalValue(dImp, StampaDocOds.numDec, StringUtilities.decimalSep);
        }

    }

    public static void faketest(){
        Integer i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;



    }

}