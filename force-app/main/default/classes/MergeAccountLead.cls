/**
*	Autore:			Mirko Simone Marinelli
*	Data creazione:	08/02/2016
*	Descrizione:	Classe controller per la pagina MergeAccountLeadPage, per unire due account o un account e un lead duplicati.
*
*	Classi di test:	Test_MergeAccountLead, Test_MergeAccountLead2
*		
*	Edit:			Ettore Scudo 22/02/2016 Aggiunte funzioni selPrincipale, NonDopio, InoltraBO, CambiaIntestazione, e qualche altra piccola modifica
*	Edit:			Ettore Scudo 21/12/2016 aggiunta segnalazione contatti duplicati
*
**/
public class MergeAccountLead {

    Map<String, Merge_Mapping__c> MappaConfig = Merge_Mapping__c.getAll();
    Map<String, MergeLeadContact__c> MappaLeadContact = MergeLeadContact__c.getAll();

    public Account a1 { get; set; }
    public Account a2 { get; set; }
    public Account a3 { get; set; }
    public Account a4 { get; set; }
    public Account a5 { get; set; }

    public Account ClientePrimario { get; set; }
    public Account ClienteSecondario { get; set; }

    public Lead l { get; set; }

    public String accIdPar1 { get; set; }
    public String accIdPar2 { get; set; }
    public String leadIdPar { get; set; }

    public Boolean isLead = false;

    public Boolean isErrorPage { get; set; }
    public String ErrorMessagePage { get; set; }
    public String SelectedRegion { get; set; }

    public Integer iPrimary { get; set; }
    public Boolean bPrimaryRO = false;

    public Boolean bSalvaSuccess { get; set; }
    public Boolean bOnlyNotDouble{ get; set; }
    public Boolean ProfileEnable { get; set; }
    public String Intestazione1 { get; set; }
    public String Intestazione2 { get; set; }
    public String Intestazione1Agg { get; set; }
    public String Intestazione2Agg { get; set; }

    public Boolean bCreaCaso { get; set; }

    public List<Mapping> listaCampi { get; set; }
    public List<Mapping> listaTuttiCampi { get; set; }

    public Map<String, List<Mapping>> mappaPadriFigli { get; set; }

    public Mapping mapg;
    public Mapping principale;

    public Boolean bSelezionabile { get; set; }
    public Boolean bEsiste { get; set; }
    public String RoleNamePr { get; set; }
    public String RoleNameSe { get; set; }

    //public String RolePrintPr {get;set;}
    //public String RolePrintSe {get;set;}

    public String RegionOwnerPr { get; set; }
    public String RegionOwnerSe { get; set; }
    public Boolean bInoltrato { get; set; }
    public String Notes { get; set; }

    //06/05/2021::SLantini::BICSWT-947 Merge Clienti FO
    public String       AreaPrimaria { get; set; }
    public User         titolareClientePrimarioUser { get; set; }
    public User         titolareClienteSecondarioUser { get; set; }
    public String       titolareClientePrimarioArea { get; set; }
    public String       titolareClienteSecondarioArea { get; set; }
    public String       titolareClientePrimarioRuolo { get; set; }
    public String       titolareClienteSecondarioRuolo { get; set; }
    public String       titolareClientePrimarioRuoloOriginale { get; set; }
    public String       titolareClienteSecondarioRuoloOriginale { get; set; }
    // public User         titolareRVMAreaAppartenenza { get; set; }
    //

    public class Mapping implements Comparable {
        public String sNomeLabel { get; set; }
        public String sNomeAccount { get; set; }
        public String sCampoPrincipale { get; set; }
        public String sCampoVincente { get; set; }
        public String val1 { get; set; }
        public String val2 { get; set; }
        public Boolean selectable { get; set; }
        public Boolean visible { get; set; }
        public String sType { get; set; }
        public String sNomeLead { get; set; }
        public String sScelta {
            get;
            set {
                if (value == null) {sScelta = '';}
                else {sScelta = value;}
            }
        }
        public Decimal iOrder { get; set; }

        public List<SelectOption> options { get; set; }

        public Mapping() {
            selectable = false;
            visible = false;
            sScelta = '';
            val1 = '';
            val2 = '';
            sCampoPrincipale = '';
            sCampoVincente = '';
            iOrder = 0;
        }

        public Integer compareTo(Object compareTo) {
            Mapping OrdinaMapping = (Mapping) compareTo;
            if (iOrder == OrdinaMapping.iOrder) return 0;
            if (iOrder < OrdinaMapping.iOrder) return -1;
            return 1;
        }
    }

    public List<Contact> MainContacts = new List<Contact>();
    public List<Contact> SecondaryContacts = new List<Contact>();

    public List<SelectOption> ListContacts = new List<SelectOption>();

    public SelectOption SoNone = new SelectOption('', '- - Nessuno - -');

    public Boolean Duplicated { get; set; }

    public List<SelectOption> getListContacts() {

        ListContacts.clear() ;

        if (!MainContacts.isEmpty()) {
            for (Contact con : MainContacts) {
                ListContacts.add(new SelectOption(con.Id, con.Name)) ;
            }
        }
        if (!ListContacts.isEmpty()) {ListContacts.add(0, SoNone);}


        System.debug('°#°#1 ingresso getlistoptions: ');
        return ListContacts;
    }

    public List<Contact> getMainContacts() {
        if (a3.Id != null && MainContacts.isEmpty()) {
            MainContacts = [
                    SELECT Id, Name, FirstName, LastName, Z_Telefono__c, Z_Cellulare__c, Z_Email__c, AccountId, MailingStreet, MailingCity,
                            MailingState, Z_ReferenteOriginale__c, Z_Segnalatore__c, Z_Nominativo_Principale__c
                            FROM Contact
                            WHERE AccountId = :a3.Id
            ];
        }
        return MainContacts;
    }

    public List<Contact> getSecondaryContacts() {

        if (a4.Id != null && SecondaryContacts.isEmpty()) {
            SecondaryContacts = [
                    SELECT Id, FirstName, LastName, Z_Telefono__c, Z_Cellulare__c, Z_Email__c, AccountId, MailingStreet, MailingCity,
                            MailingState, Z_ReferenteOriginale__c, Z_Segnalatore__c, Z_Nominativo_Principale__c
                            FROM Contact
                            WHERE AccountId = :a4.Id
            ];
        }
        return SecondaryContacts;
    }

    public PageReference DeduplicaContatti() {
        //Edit EScudo. bypass triggers
        WFCAFGUtilities.stop = true;
        List<Contact> updateCons = new List<Contact>();

        System.debug('§§§MainContacts: ' + MainContacts);
        System.debug('§§§SecondaryContacts: ' + SecondaryContacts);

        for (Contact con : SecondaryContacts) {

            if (con.Z_ReferenteOriginale__c != null) {

                con.Z_Nominativo_Principale__c = false;

                if (con.Z_Segnalatore__c == null) {
                    con.Z_Segnalatore__c = UserInfo.getUserId();
                }
            }

            //controllo se tra i contatti dell'account pricipale c'è un contatto principale
            Boolean contPrincPresente = false;
            for (Contact cont : MainContacts) {
                if (cont.Z_Nominativo_Principale__c) {
                    contPrincPresente = true;
                }
            }

            if (contPrincPresente) {
                con.Z_Nominativo_Principale__c = false;
            }

            updateCons.add(con); // Edit escudo all contacts are updated with nominativo principale = false
        }

        Duplicated = true;
        System.debug('§§§updateCons: ' + updateCons);
        update updateCons;

        if (a3 != null && !a3.ADSF__BillingValidated__c) {

            PageReference NonValidated = new PageReference('/apex/ADSF__VFP_AddressVerification?recordId=' + a3.Id);
            NonValidated.setRedirect(true);
            return NonValidated;

        } else {
            return null;
        }
    }

    public PageReference SalvaAccount() {

        Savepoint sp = Database.setSavepoint();
        bSalvaSuccess = false;

        try {

            //Edit EScudo. bypass triggers
            WFCAFGUtilities.stop = true;
            VariabiliStatiche.runCaseCostiTktFromMerge = true;  //edit EScudo 06/09/17 to fire trigger Caso_BI_BU_CostiTkt
            Database.DMLOptions dml = new Database.DMLOptions();
            dml.duplicateRuleHeader.allowSave = true;

            a3 = new Account();
            a4 = new Account();
            String ErroreSalvataggio = '';

            for (Mapping mappaSalva : listaTuttiCampi) {

                System.debug('§§§mappaSalva.sNomeAccount: ' + mappaSalva.sNomeAccount + ' -> ' + mappaSalva.sScelta);

                if ((mappaSalva.sType == 'STRING' || mappaSalva.sType == 'TEXTAREA' || mappaSalva.sType == 'URL' || mappaSalva.sType == 'PHONE'
                        || mappaSalva.sType == 'EMAIL' || mappaSalva.sType == 'PICKLIST')) {

                    a3.put(mappaSalva.sNomeAccount, mappaSalva.sScelta);
                }

                if (mappaSalva.sType == 'DOUBLE') {
                    if (mappaSalva.sScelta != '') {a3.put(mappaSalva.sNomeAccount, Decimal.valueOf(mappaSalva.sScelta));}
                }

                if (mappaSalva.sType == 'BOOLEAN') {
                    if (mappaSalva.sScelta == 'true') {a3.put(mappaSalva.sNomeAccount, true);}
                    else {
                        a3.put(mappaSalva.sNomeAccount, false);
                    }
                }

                if (mappaSalva.sType == 'DATE') {
                    if (mappaSalva.sScelta != '') {
                        String SCELTA_DATA = mappaSalva.sScelta;
                        String anno = SCELTA_DATA.substring(0, 4);
                        Integer year = Integer.valueOf(anno);
                        String mese = SCELTA_DATA.substring(5, 7);
                        Integer month = Integer.valueOf(mese);
                        String giorno = SCELTA_DATA.substring(8, 10);
                        Integer day = Integer.valueOf(giorno);
                        Date DataGiusta = Date.newInstance(year, month, day);
                        a3.put(mappaSalva.sNomeAccount, DataGiusta);
                    }
                }

                if (mappaSalva.sType == 'FORMULA') {
                    continue;
                }

                if (mappaSalva.sNomeAccount == Cost.Seleziona_Principale) {
                    a3.put(Account.Id, mappaSalva.sScelta);
                }
            }

            System.debug('##### ingresso Salva: ' + a3.Id);
            System.debug('§§§§§before a3.ownerId: ' + a3.OwnerId);
            System.debug('§§§§§before a3.Z_Canale_Territori__c: ' + a3.Z_Canale_Territori__c);

            //Aggiunta FLeonardo -- BICSWT-1743 07 Marzo 2024 -- Inizio

            Utility__c uTcs = Utility__c.getInstance();
            if(uTcs.AbilitaJKCertificato__c == true){
                a3.JK_Certificato__c = true;
            }

            //Aggiunta FLeonardo -- BICSWT-1743 07 Marzo 2024 -- Fine

            Database.update(a3, dml);

            System.debug('§§§§§after a3.ownerId: ' + a3.OwnerId);
            System.debug('§§§§§ a3.Z_Canale_Territori__c: ' + a3.Z_Canale_Territori__c);

            if (l != null) {

                ErroreSalvataggio = CreaContatto();

                System.debug('°°°ErroreSalvataggio: ' + ErroreSalvataggio);
                if (ErroreSalvataggio == '') {
                    delete l;
                }

            } else {
                System.debug('°°°ErroreSalvataggio2: ' + ErroreSalvataggio);
                ErroreSalvataggio = UpdateAccountSecondario();

                Integer numCont3 = [
                        SELECT COUNT()
                                FROM Contact
                                WHERE AccountId = :a3.Id
                ];

                Integer numCont4 = [
                        SELECT COUNT()
                                FROM Contact
                                WHERE AccountId = :a4.Id
                ];

                if (numCont3 == 0 || numCont4 == 0) {
                    Duplicated = true;
                }
            }

            if (bCreaCaso && ErroreSalvataggio == '') {

                System.debug('§§§creo caso');
                CreaCaso();
            }

            bSalvaSuccess = true;

        } catch (Exception e) {

            Database.rollback(sp);

            SystemMessage.messageError(e);
        }

        return (bSalvaSuccess && Duplicated ? new PageReference('/' + a3.Id) : null);
    }

    //Genera contatto dal lead
    public String CreaContatto() {

        Lead OldLead = QueryLeadContact(l.Id);
        String sInsertError = '';

        Contact newCont = new Contact();
        newCont.AccountId = a3.Id;

        Set<String> Keys = MappaLeadContact.keySet();
        for (String chiave : Keys) {

            MergeLeadContact__c leadContact = MappaLeadContact.get(chiave);
            if (leadContact.Attivo__c) {
                newCont.put(leadContact.NomeContact__c, OldLead.get(leadContact.Name));
            }
        }

        //modifica Ettore: 15/02/16 macrocat contatto deve essere uguale a quella del cliente associato
        newCont.Z_MacroCat__c = a3.Z_MacroCat__c;
        //22/05/2017:ABorsani: CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        newCont.Z_Nominativo_Principale__c = true;

        //11/12/2018:ABorsani:aggiunto per GDPR - Parte I
        newCont.Z_isRunMerge__c = true;
        //

        insert newCont;

        //11/12/2018:ABorsani:aggiunto per GDPR - Parte I
        update new Contact(Id = newCont.Id,
                Z_isRunMerge__c = false);
        //

        UpdateUtentePortale(newCont.Id);
        return sInsertError;
    }

    public String UpdateAccountSecondario() {
        Database.DMLOptions dml = new Database.DMLOptions();
        dml.duplicateRuleHeader.allowSave = true;

        String sErrore = '';
        a4.Z_Stato_Cliente__c = Cost.Stato_nominativo_Cancellazione;

        Id checkID1 = accIdPar1;
        Id checkID2 = accIdPar2;

        if (a3.Id == checkID1) {
            a4.Id = accIdPar2;
        }

        if (a3.Id == checkID2) {
            a4.Id = accIdPar1;
        }

        //01/06/2017:ABorsani:commentato per inutilizzo CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //for(contact con: SecondaryContacts)
        //    con.accountId = a3.Id;
        Database.update(a4, dml);

        List<MergeRelatedList__c> lists = MergeRelatedList__c.getAll().values();
        Batch_MoveChildsMerged batch = new Batch_MoveChildsMerged();

        batch.listOfChilds = lists;
        batch.idAccountTarget = a3.Id;
        batch.idAccountSource = a4.Id;
        Database.executeBatch(batch);

        return sErrore;
    }

    public MergeAccountLead() {

        listaCampi = new List<Mapping>();
        listaTuttiCampi = new List<Mapping>();
        mappaPadriFigli = new Map<String, List<Mapping>>();

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        accIdPar1 = mapParams.get('acc1');
        System.debug('SLantini::accIdPar1 '+ accIdPar1);
        accIdPar2 = mapParams.get('acc2');
        leadIdPar = mapParams.get('leadId');

        mapg = new Mapping();

        isErrorPage = false;
        bSalvaSuccess = false;
        bOnlyNotDouble = false;
        bInoltrato = false;
        ProfileEnable = false;
        bCreaCaso = false;
        Duplicated = false;

        Boolean bSelezionabile = false;
        Boolean bEsiste = false;

        Notes = '';
        Intestazione1 = '';
        Intestazione2 = '';
        Intestazione1Agg = '';
        Intestazione2Agg = '';
        ErrorMessagePage = null;

        String RoleNamePr = '';
        String RoleNameSe = '';
        String RegionOwnerPr = '';
        String RegionOwnerSe = '';

        iPrimary = 0;

        UserPermission__c userPermission = UserPermission__c.getInstance();
        ProfileEnable = userPermission.Merge_Clienti_Fatt__c;
        bCreaCaso = userPermission.Merge_Crea_Caso__c;

        System.debug('§§§controlli preliminari: ');
        String ErrorePagina = ControlliPreliminari();

        if (ErrorePagina != null) {
            System.debug('&&&&&&&&&&ErrorePagina:' + ErrorePagina);
            ErrorMessagePage = ErrorePagina;
            isErrorPage = true;
            return;
        }

        SelezionaPrimario();
        //06/05/2021::SLantini::BICSWT-947 Merge Clienti FO
        SelezioneAreaPrimaria(); //da implementare
        System.debug('$$$$$$$$$$$iPrimary: ' + iPrimary);
        if (iPrimary == 1) {
            ClientePrimario = a1;
            if (a2 != null) {
                ClienteSecondario = a2;
            }
        } else {
            ClientePrimario = a2;
            ClienteSecondario = a1;
        }
        CreaTabella();
        CambiaIntestazione();
        a5 = new Account(Id = principale.sScelta);

    }

    public String ControlliPreliminari() {
        System.debug('Controlli Preliminari');
        String MessaggioErrore = null;
        String SecondoParametro = null;
        String MacroCat = null;
        Boolean bCheckType = false;
        Id Id1 = null;
        Id Id2 = null;
        if (accIdPar1 == 'null') {accIdPar1 = null;}
        if (accIdPar2 == 'null') {accIdPar2 = null;}
        if (leadIdPar == 'null') { leadIdPar = null;}
        //Esistenza Paramentri
        if (accIdPar1 == null) {
            MessaggioErrore = Label.Merge_Err_First_Account;
        } else {
            if (accIdPar2 == null && leadIdPar == null) {
                MessaggioErrore = Label.Merge_Err_Second_Parameter;
            }
            if (accIdPar2 != null && leadIdPar != null) {
                MessaggioErrore = Label.Merge_Err_Three_Parameters;
            }
        }

        if (MessaggioErrore == null) {
            if (accIdPar2 != null) {
                SecondoParametro = accIdPar2;
            } else {
                SecondoParametro = leadIdPar;
            }
            // Controllo del tipo di oggetti
            Id1 = Id.valueOf(accIdPar1);
            Id2 = Id.valueOf(SecondoParametro);
            if (Schema.Account.SObjectType != Id1.getSobjectType()) {
                MessaggioErrore = Label.Merge_Err_First_No_Account;
            }
            if (MessaggioErrore == null && Schema.Account.SObjectType != Id2.getSobjectType() && Schema.Lead.SObjectType != Id2.getSobjectType()) {
                MessaggioErrore = Label.Merge_Err_Second_No_Account_Lead;
            }
        }
        // Merge dello stesso record
        if (MessaggioErrore == null && accIdPar1 == SecondoParametro) {
            MessaggioErrore = Label.Merge_Err_Same_Record;
        }

        // Controllo su recordType dell'account
        if (MessaggioErrore == null && !checkRecordTypes()) {
            MessaggioErrore = Label.Merge_Err_Anagrafica;
        }


        //Controllo fatturabilità user
        if (MessaggioErrore == null) {
            if (a2 != null && (!a1.Z_Stato_Fatt__c || !a2.Z_Stato_Fatt__c) && !ProfileEnable) {
                MessaggioErrore = Label.Merge_Err_User_Disable;
            }
        }

        // Controllo su MacroCat del cliente
        if (MessaggioErrore == null) {
            MacroCat = a1.Z_MacroCat__c;
            if (MacroCat == 'CAT' || MacroCat == 'GG') {
                bOnlyNotDouble=true;
//                MessaggioErrore = Label.Merge_Err_Macrocategoria;
            }
            if (MessaggioErrore == null && a2 != null) {
                MacroCat = a2.Z_MacroCat__c;
                if (MacroCat == 'CAT' || MacroCat == 'GG') {
                    bOnlyNotDouble=true;
//                    MessaggioErrore = Label.Merge_Err_Macrocategoria;
                }
            }
        }

        //Controllo nazionalità non devono essere stranieri
        if (MessaggioErrore == null) {
            String Naz1 = a1.BillingCountry;
            String Naz2 = null;
            if (a2 == null) {
                Naz2 = l.Country;
            } else {
                Naz2 = a2.BillingCountry;
            }

            if (Naz1 != 'IT') {MessaggioErrore = Label.Merge_Err_Country;}


            if (MessaggioErrore == null && a2 != null && Naz2 != 'IT') {MessaggioErrore = Label.Merge_Err_Country;}


            if (MessaggioErrore == null && a2 == null && Naz2 != 'IT' && Naz2 != '' && Naz2 != null) {MessaggioErrore = Label.Merge_Err_Country;}
        }

        //Controllo MacroCategoria
        if (MessaggioErrore == null && a2 == null) {
            if (l.Z_Macrocategoria__c != 'CFI' || a1.Z_MacroCat__c != 'CFI') {
                MessaggioErrore = Label.Merge_Err_Macrocategoria;
            }
        }

        // Controllo stato cliente
        if (MessaggioErrore == null) {
            String ClienteAttivo1 = a1.Z_Stato_Cliente__c;
            String ClienteAttivo2 = null;
            if (a2 != null) {
                ClienteAttivo2 = a2.Z_Stato_Cliente__c;
            }

            if (ClienteAttivo1 != 'Attivo') {
                MessaggioErrore = Label.Merge_Err_Account_Status;
            }
            if (a2 != null && ClienteAttivo2 != 'Attivo') {
                MessaggioErrore = Label.Merge_Err_Account_Status;
            }
        }

        // Controllo anagrafica Esic
        if (!bOnlyNotDouble && MessaggioErrore == null && a2 != null && !checkEsic()) {
            MessaggioErrore = Label.Merge_Err_Esic;
        }

        if (MessaggioErrore != null) {
            SystemMessage.messageError(MessaggioErrore);
        }

        return MessaggioErrore;
    }

    public Boolean checkEsic() {

        List<Z_Codice_Cliente_Bic_Esic__c> Esic1 = [
                SELECT Id, Name
                        FROM Z_Codice_Cliente_Bic_Esic__c
                        WHERE Id_Account__c = :accIdPar1
                                AND Z_Flag_Obsoleto_Esic__c = FALSE
        ];
        List<Z_Codice_Cliente_Bic_Esic__c> Esic2 = [
                SELECT Id, Name
                        FROM Z_Codice_Cliente_Bic_Esic__c
                        WHERE Id_Account__c = :accIdPar2
                                AND Z_Flag_Obsoleto_Esic__c = FALSE
        ];
        if (!Esic1.isEmpty() && !Esic2.isEmpty()) {
            return false;
        } else {
            return true;
        }
    }

    public Boolean checkRecordTypes() {
        String sCheck1 = null;
        String sCheck2 = null;

        a1 = QueryAccount(accIdPar1);
        if (accIdPar2 != null) {
            a2 = QueryAccount(accIdPar2);
            sCheck2 = a2.RecordType.Name;
        } else {
            l = QueryLead(leadIdPar);
        }

        sCheck1 = a1.RecordType.Name;
        if ((sCheck2 == null && sCheck1 == 'Anagrafica Base') || (sCheck2 == 'Anagrafica Base' && sCheck1 == 'Anagrafica Base')) {
            return true;
        } else {
            return false;
        }
    }

    public void SelezionaPrimario() {
        Boolean sNonFatt1 = false;
        Boolean sNonFatt2 = false;
        System.debug('### a1 ' + a1);
        Decimal numeroContratti1 = a1.Z_NumeroContratti__c;
        sNonFatt1 = a1.Z_Stato_Fatt__c;
        if (l == null) {
            sNonFatt2 = a2.Z_Stato_Fatt__c;
            Decimal numeroContratti2 = a2.Z_NumeroContratti__c;
            if ((sNonFatt1 && sNonFatt2) || (!sNonFatt1 && !sNonFatt2)) {
                iPrimary = 2;
                bPrimaryRO = false;
                ClientePrimario = a2;
                ClienteSecondario = a1;
                if (sNonFatt1 && sNonFatt2) {
                    // Cliente1 non fatturabile, Cliente2 non fatturabile. Se SOLO uno dei due ha un contratto, il primario è quello con il contratto
                    if (numeroContratti1 > 0 && numeroContratti2 == 0) {
                        iPrimary = 1;
                        bPrimaryRO = true;
                        ClientePrimario = a1;
                        ClienteSecondario = a2;
                    } else if (numeroContratti1 == 0 && numeroContratti2 > 0) {
                        iPrimary = 2;
                        bPrimaryRO = true;
                        ClientePrimario = a2;
                        ClienteSecondario = a1;
                    }
                }
            }
            if (sNonFatt1 && !sNonFatt2) {
                // Cliente1 non fatturabile/Cliente2 fatturabili: il primario è il cliente 2 che non può essere cambiato
                iPrimary = 2;
                bPrimaryRO = true;
                ClientePrimario = a2;
                ClienteSecondario = a1;
            }
            if (!sNonFatt1 && sNonFatt2) {
                // Cliente2 non fatturabile/Cliente1 fatturabili: il primario è il cliente 1 che non può essere cambiato
                iPrimary = 1;
                bPrimaryRO = true;
                ClientePrimario = a1;
                ClienteSecondario = a2;
            }
        } else {
            // Cliente/Lead: il primario è il primo account e non può essere cambiato
            iPrimary = 1;
            bPrimaryRO = true;
            ClientePrimario = a1;
        }
    }

    public void CreaTabella() {
        Set<String> Keys = MappaConfig.keySet();
        for (String chiave : Keys) {
            Merge_Mapping__c m = MappaConfig.get(chiave);
            if (m.Attivo__c) {
                Mapping mappaDesign = new Mapping();
                Mapping figli = new Mapping();
                mappaDesign.sNomeLabel = Schema.getGlobalDescribe().get('Account').getDescribe().fields.getMap().get(chiave).getDescribe().getLabel();
                mappaDesign.sNomeAccount = chiave;
                mappaDesign.sCampoPrincipale = m.Campo_Principale__c;
                mappaDesign.sCampoVincente = m.Campo_Vincente__c;
                if (a1.get(chiave) == null) {
                    mappaDesign.val1 = '';
                } else {
                    mappaDesign.val1 = '' + a1.get(chiave);
                    if (chiave == 'Name') {
                        Intestazione1 = mappaDesign.val1;
                    }
                }

                if (a2 != null) {
                    if (a2.get(chiave) == null) {
                        mappaDesign.val2 = '';
                    } else {
                        mappaDesign.val2 = '' + a2.get(chiave);
                        if (chiave == 'Name') {
                            Intestazione2 = mappaDesign.val2;
                        }
                    }
                } else if (l != null) {
                    if (m.Nome_Lead__c == null) {
                        mappaDesign.val2 = '';
                    } else {
                        if (l.get(m.Nome_Lead__c) == null) {
                            mappaDesign.val2 = '';
                        } else {
                            mappaDesign.val2 = '' + l.get(m.Nome_Lead__c);
                            if (chiave == 'Name') {
                                Intestazione2 = mappaDesign.val2;
                            }
                        }
                    }
                }

                if (mappaDesign.sCampoVincente == 'SUM') {
                    // EScudo 25/10/17: se campo vincente non posso avere lead
                    if (a2 != null && mappaDesign.val1 != '' && mappaDesign.val1 != null && mappaDesign.val2 != '' && mappaDesign.val2 != null) {
                        if (mappaDesign.val1 == '' || mappaDesign.val1 == null) {
                            mappaDesign.val1 = '0';
                        }
                        if (mappaDesign.val2 == '' || mappaDesign.val2 == null) {
                            mappaDesign.val2 = '0';
                        }
                        mappaDesign.sScelta = '' + (Decimal.valueOf(mappaDesign.val1) + Decimal.valueOf(mappaDesign.val2));
                        System.debug('çççSomma di ' + mappaDesign.sNomeAccount + ' = ' + mappaDesign.sScelta);
                    }
                } else if (mappaDesign.sCampoVincente == 'MAX') {
                    // EScudo 25/10/17: se campo vincente non posso avere lead
                    if (a2 != null) {
                        System.debug('§§§mappaDesign.sNomeAccount: ' + mappaDesign.sNomeAccount);
                        System.debug('§§§mappaDesign.val1: ' + mappaDesign.val1 + ' mappaDesign.val2: ' + mappaDesign.val2);
                        if (mappaDesign.val1 == 'false' && mappaDesign.val2 == 'false') {
                            mappaDesign.sScelta = 'false';
                        } else if (mappaDesign.val1 == 'true' || mappaDesign.val2 == 'true') {
                            mappaDesign.sScelta = 'true';
                        } else {
                            mappaDesign.sScelta = '' + (Math.max((mappaDesign.val1 == '' ? 0 : Integer.valueOf(mappaDesign.val1)),
                                    (mappaDesign.val2 == '' ? 0 : Integer.valueOf(mappaDesign.val2))));
                        }
                    }
                }


                if (iPrimary == 1 && mappaDesign.sCampoVincente != 'SUM' && mappaDesign.sCampoVincente != 'MAX') {
                    if (mappaDesign.val1 == '' && mappaDesign.val2 != '') {
                        mappaDesign.sScelta = mappaDesign.val2;
                    }
                    if (mappaDesign.val1 != '' && mappaDesign.val2 == '') {
                        mappaDesign.sScelta = mappaDesign.val1;
                    }
                    if (mappaDesign.val1 != '' && mappaDesign.val2 != '') {
                        mappaDesign.sScelta = mappaDesign.val1;
                    }
                    if (mappaDesign.val1 == '' && mappaDesign.val2 == '') {
                        mappaDesign.sScelta = mappaDesign.val1;m.Visibile__c = false;
                    }

                    if (chiave == 'Z_MacroArea__c') {
                        SelectedRegion = mappaDesign.sScelta;
                    }
                } else if (iPrimary == 2 && mappaDesign.sCampoVincente != 'SUM' && mappaDesign.sCampoVincente != 'MAX') {
                    if (mappaDesign.val1 == '' && mappaDesign.val2 != '') {
                        mappaDesign.sScelta = mappaDesign.val2;
                    }
                    if (mappaDesign.val1 != '' && mappaDesign.val2 == '') {
                        mappaDesign.sScelta = mappaDesign.val1;
                    }
                    if (mappaDesign.val1 != '' && mappaDesign.val2 != '') {
                        mappaDesign.sScelta = mappaDesign.val2;
                    }
                    if (mappaDesign.val1 == '' && mappaDesign.val2 == '') {
                        mappaDesign.sScelta = mappaDesign.val2;m.Visibile__c = false;
                    }

                    if (chiave == 'Z_MacroArea__c') {
                        SelectedRegion = mappaDesign.sScelta;
                    }
                }
                mappaDesign.options = new List<SelectOption>();

                if (mappaDesign.val1 == mappaDesign.val2) {
                    mappaDesign.options.add(new SelectOption(mappaDesign.val1, mappaDesign.val1));
                    m.Selezionabile__c = false;
                } else {
                    mappaDesign.options.add(new SelectOption(mappaDesign.val1, mappaDesign.val1));
                    if (a2 != null) {
                        mappaDesign.options.add(new SelectOption(mappaDesign.val2, mappaDesign.val2));
                    } else {
                        if (m.Nome_Lead__c != null) {
                            mappaDesign.options.add(new SelectOption(mappaDesign.val2, mappaDesign.val2));
                        }
                    }
                }

                mappaDesign.visible = m.Visibile__c;
                mappaDesign.selectable = m.Selezionabile__c;
                mappaDesign.iOrder = m.Ordine__c;
                mappaDesign.sType = m.Tipo__c;
                mappaDesign.sNomeLead = m.Nome_Lead__c;
                listaTuttiCampi.add(mappaDesign);

                if (l != null && m.Visibile__c && m.Nome_Lead__c != null) {
                    listaCampi.add(mappaDesign);
                } else if (a2 != null && m.Visibile__c) {
                    listaCampi.add(mappaDesign);
                }

                if (mappaDesign.sCampoPrincipale != '' && mappaDesign.sCampoPrincipale != null) {
                    if (mappaPadriFigli.containsKey(mappaDesign.sCampoPrincipale)) {
                        List<Mapping> listaFigliAggregati = mappaPadriFigli.get(mappaDesign.sCampoPrincipale);
                        listaFigliAggregati.add(mappaDesign);
                    } else {
                        List<Mapping> listaFigliAggregati = new List<Mapping>();
                        listaFigliAggregati.add(mappaDesign);
                        mappaPadriFigli.put(mappaDesign.sCampoPrincipale, listaFigliAggregati);
                    }
                }
            }// FINE ATTIVO
        }// FINE FOR
        if (a2 != null) {
            TitolaritaNew();
        }
        SelPrincipale();
        listaCampi.sort();
        listaTuttiCampi.sort();
        System.debug('°°° listaCampi: ' + listaCampi);
    }

    //06/05/2021::SLantini::BICSWT-947 Merge Clienti FO
    public void SelezioneAreaPrimaria(){
        try {
            titolareClientePrimarioUser = [select id,Z_Area__c,UserRole.Name,name from user where id = :ClientePrimario.ownerid];
            titolareClienteSecondarioUser = [select id,Z_Area__c,UserRole.Name,name from user where id = :ClienteSecondario.ownerid];
            titolareClientePrimarioArea = titolareClientePrimarioUser.Z_Area__c;
            titolareClienteSecondarioArea = titolareClienteSecondarioUser.Z_Area__c;
            titolareClientePrimarioRuoloOriginale = String.valueOf(titolareClientePrimarioUser.UserRole.Name).substring(0, 3);
            titolareClienteSecondarioRuoloOriginale = String.valueOf(titolareClienteSecondarioUser.UserRole.Name).substring(0, 3);

            for (String area : Cost.ruoliAreaManager.split(',')) {
                if (titolareClientePrimarioUser.UserRole.Name.contains(area)) {
                    titolareClientePrimarioRuolo = Cost.AreaManager;
                }
                if (titolareClienteSecondarioUser.UserRole.Name.contains(area)) {
                    titolareClienteSecondarioRuolo = Cost.AreaManager;
                }
            }
            for (String area : Cost.ruoliFTC.split(',')) {
                if (titolareClientePrimarioUser.UserRole.Name.contains(area)) {
                    titolareClientePrimarioRuolo = Cost.FTC;
                }
                if (titolareClienteSecondarioUser.UserRole.Name.contains(area)) {
                    titolareClienteSecondarioRuolo = Cost.FTC;
                }
            }

            if (titolareClientePrimarioRuolo == null) {
                titolareClientePrimarioRuolo = Cost.NA;
            }
            if (titolareClienteSecondarioRuolo == null) {
                titolareClienteSecondarioRuolo = Cost.NA;
            }

            //Calcolo area primaria
            if (Cost.areeAppartenenzaPrimarie.contains(titolareClientePrimarioUser.Z_Area__c)) {
                AreaPrimaria = titolareClientePrimarioUser.Z_Area__c;
            } else {
                AreaPrimaria = ClientePrimario.Z_MacroArea__c;
            }
        }catch(Exception e){

        }
    }

    public void TitolaritaNew() {

        String roleMan = Cost.RUOLO_RVM;
        System.debug('MergeAccountlead::Titolarita::Begin');
        bSelezionabile = false;
        bEsiste = false;
        if (ClientePrimario.Owner.UserRole != null) {
            RoleNamePr = String.valueOf(ClientePrimario.Owner.UserRole.Name).substring(0, 3);
            //RolePrintPr = String.valueOf(ClientePrimario.Owner.UserRole.Name).substring(0,3);
        } else {
            RoleNamePr = roleMan;
            //RolePrintPr = '-RM';
        }
        if (ClienteSecondario.Owner.UserRole != null) {
            RoleNameSe = String.valueOf(ClienteSecondario.Owner.UserRole.Name).substring(0, 3);
            //RolePrintSe = String.valueOf(ClienteSecondario.Owner.UserRole.Name).substring(0,3);
        } else {
            RoleNameSe = roleMan;
            //RolePrintSe = '-RM';
        }
        //13/06/18, EScudo_ Changed Z_Region_Utente__c with Z_Area__c
        //RegionOwnerPr = ClientePrimario.Owner.Z_Region_Utente__c;
        //RegionOwnerSe = ClienteSecondario.Owner.Z_Region_Utente__c;
        RegionOwnerPr = ClientePrimario.Owner.Z_Area__c;
        RegionOwnerSe = ClienteSecondario.Owner.Z_Area__c;

        Mapping Ownersh = new Mapping();

        for (Mapping titolare : listaTuttiCampi) {
            if (titolare.sNomeAccount == 'OwnerId') {
                bEsiste = true;
                Ownersh = titolare;
                break;
            }
        }
        if (!bEsiste) {
            Ownersh.options = new List<SelectOption>();
            Ownersh.sNomeLabel = 'Titolare';
            Ownersh.sNomeAccount = 'OwnerId';
            Ownersh.sType = 'STRING';
            Ownersh.iOrder = 410;
            System.debug('ClientePrimario: ' + ClientePrimario.Id + 'iPrimary: ' + iPrimary);
            if (iPrimary == 1) {
                Ownersh.val1 = ClientePrimario.Owner.Name + ' (' + RoleNamePr + ')';
                Ownersh.val2 = ClienteSecondario.Owner.Name + ' (' + RoleNameSe + ')';
            } else {
                Ownersh.val2 = ClientePrimario.Owner.Name + ' (' + RoleNamePr + ')';
                Ownersh.val1 = ClienteSecondario.Owner.Name + ' (' + RoleNameSe + ')';
            }
            listaTuttiCampi.add(Ownersh);
            listaCampi.add(Ownersh);
        }
        if (ClientePrimario.OwnerId == ClienteSecondario.OwnerId) {
            Ownersh.sScelta = ClientePrimario.OwnerId;
            Ownersh.options.add(new SelectOption(ClientePrimario.OwnerId, Ownersh.val1));
            bSelezionabile = false;
        } else {
            //Area Manager o altro ruolo non di vendita vs FTC
            if (titolareClientePrimarioRuolo == Cost.FTC && titolareClienteSecondarioRuolo == Cost.AreaManager) {
                System.debug('in1');
                Ownersh.sScelta = ClientePrimario.OwnerId;
                bSelezionabile = false;
            }else if (titolareClienteSecondarioRuolo == Cost.FTC && titolareClientePrimarioRuolo == Cost.AreaManager) {
                System.debug('in2');
                Ownersh.sScelta = ClienteSecondario.OwnerId;
                bSelezionabile = false;
            }
            //2 FTC della stessa area
            else if (titolareClientePrimarioRuolo == Cost.FTC && titolareClienteSecondarioRuolo == Cost.FTC && titolareClientePrimarioArea == titolareClienteSecondarioArea) {
                System.debug('in3');
                Ownersh.sScelta = ClientePrimario.OwnerId;
                bSelezionabile = true;
            }
            //2 FTC di aree diverse di cui 1 è quella primaria
            else if (titolareClientePrimarioRuolo == Cost.FTC && titolareClienteSecondarioRuolo == Cost.FTC && AreaPrimaria == titolareClientePrimarioArea && titolareClientePrimarioArea != titolareClienteSecondarioArea) {
                System.debug('in4');
                Ownersh.sScelta = ClientePrimario.OwnerId;
                bSelezionabile = false;
            }
            else if (titolareClientePrimarioRuolo == Cost.FTC && titolareClienteSecondarioRuolo == Cost.FTC && AreaPrimaria == titolareClienteSecondarioArea && titolareClientePrimarioArea != titolareClienteSecondarioArea) {
                System.debug('in5');
                Ownersh.sScelta = ClienteSecondario.OwnerId;
                bSelezionabile = false;
            }
            //2 FTC di aree diverse, <> AREA primaria
            else if (titolareClientePrimarioRuolo == Cost.FTC && titolareClienteSecondarioRuolo == Cost.FTC && AreaPrimaria!= titolareClienteSecondarioArea && AreaPrimaria!= titolareClientePrimarioArea && titolareClientePrimarioArea != titolareClienteSecondarioArea) {
                System.debug('in6');
                Ownersh.sScelta = ClientePrimario.OwnerId;
                bSelezionabile = true;
            }
            //Area manager dell'Area primaria vs qualsiasi ruolo non FTC
            else if (titolareClientePrimarioRuolo == Cost.AreaManager && titolareClienteSecondarioRuolo == Cost.NA && AreaPrimaria == titolareClientePrimarioArea) {
                System.debug('in7');
                Ownersh.sScelta = ClientePrimario.OwnerId;
                bSelezionabile = false;
            }
            //- tutti gli altri casi
            else{
                System.debug('in8');
                Ownersh.sScelta = ClientePrimario.OwnerId;
                bSelezionabile = false;
            }
            if (iPrimary == 1) {
                Ownersh.options.add(new SelectOption(ClientePrimario.OwnerId, Ownersh.val1));
                Ownersh.options.add(new SelectOption(ClienteSecondario.OwnerId, Ownersh.val2));
            } else {
                Ownersh.options.add(new SelectOption(ClienteSecondario.OwnerId, Ownersh.val1));
                Ownersh.options.add(new SelectOption(ClientePrimario.OwnerId, Ownersh.val2));
            }
        }
        Ownersh.selectable = bSelezionabile;
        Ownersh.visible = true;
        System.debug('°°°Ownersh: ' + Ownersh);
        System.debug('°°°Ownersh.sScelta: ' + Ownersh.sScelta);
        System.debug('°°°RoleNamePr: ' + RoleNamePr + ' RoleNameSe: ' + RoleNameSe);
        System.debug('°°°SelectedRegion: ' + SelectedRegion);
    }
    //

    public Account QueryAccount(String AccountID) {
        String sQuery = 'SELECT Id, RecordType.Name, OwnerId, Owner.Name, Owner.UserRole.Name, Owner.Z_Area__c, Z_Stato_Cliente__c';
        Set<String> Keys = MappaConfig.keySet();

        for (String chiave : Keys) {
            Merge_Mapping__c m = MappaConfig.get(chiave);
            if (m.Attivo__c) {
                sQuery = sQuery + ', ' + chiave ;
            }
        }
        sQuery = sQuery + ' FROM Account WHERE Id =: AccountID';
        List<Account> acc = Database.query(sQuery);
        if (acc.size() > 0) {
            return acc[0];
        } else {
            return null;
        }
    }

    public Lead QueryLead(String LeadID) {
        String sQuery = 'SELECT Id, OwnerId, Owner.Name';
        Set<String> Keys = MappaConfig.keySet();
        for (String chiave : Keys) {
            Merge_Mapping__c m = MappaConfig.get(chiave);
            if (m.Attivo__c && m.Nome_Lead__c != null) {
                sQuery = sQuery + ', ' + m.Nome_Lead__c;
            }
        }
        sQuery = sQuery + ' FROM Lead WHERE Id =: LeadID';
        List<Lead> lea = Database.query(sQuery);
        if (lea.size() > 0) {
            return lea[0];
        } else {
            return null;
        }
    }

    public Lead QueryLeadContact(String LeadID) {
        String sQuery = 'SELECT Id';
        Set<String> Keys = MappaLeadContact.keySet();
        for (String chiave : Keys) {
            MergeLeadContact__c m = MappaLeadContact.get(chiave);
            if (m.Attivo__c) {
                sQuery = sQuery + ', ' + m.Name;
            }
        }
        sQuery = sQuery + ' FROM Lead WHERE Id =: LeadID';
        List<Lead> lea = Database.query(sQuery);
        if (lea.size() > 0) {
            return lea[0];
        } else {
            return null;
        }
    }

    public PageReference GoToAccount() {
        PageReference paginaAccount = new PageReference('/' + a3.Id);
        return paginaAccount;
    }

    public PageReference GoToNonValidated() {
        PageReference NonValidated = new PageReference('/apex/ADSF__VFP_AddressVerification?recordId=' + a3.Id);
        NonValidated.setRedirect(true);
        return NonValidated;
    }

    public void UpdateUtentePortale(String ContactId) {
        String LeadId = l.Id;
        String sQuery = 'SELECT Id, Z_Contatto__c, Z_Lead__c FROM Z_PortalUser__c WHERE Z_Lead__c =: LeadId';
        List<Z_PortalUser__c> UtentePortale = Database.query(sQuery);
        for (Integer i = 0; i < UtentePortale.size(); i++) {
            UtentePortale[i].Z_Contatto__c = ContactId;
            UtentePortale[i].Z_Lead__c = null;
        }
        update UtentePortale;
    }

    public void ChangeOption() {
        if (a2 != null) {
            String NewPrimary = '';
            for (Mapping primario : listaTuttiCampi) {
                if (primario.sNomeAccount == Cost.Seleziona_Principale) {
                    NewPrimary = primario.sScelta;
                    break;
                }
            }
            if (accIdPar1 == NewPrimary) {
                ClientePrimario = a1;
                ClienteSecondario = a2;
            } else if (accIdPar2 == NewPrimary) {
                ClientePrimario = a2;
                ClienteSecondario = a1;
            }
        }
        CalcolaFigli();
        if (a2 != null) {
            TitolaritaNew();
        }

    }

    public void CalcolaFigli() {
        Set<String> CampiPadre = mappaPadriFigli.keySet();
        String sceltaPadre;
        String val1Padre;
        for (String k : CampiPadre) {
            for (Mapping m : listaTuttiCampi) {
                if (m.sNomeAccount == k) {
                    sceltaPadre = m.sScelta;
                    val1Padre = m.val1;
                    break;
                }
            }

            List<Mapping> listaFigliAggregati = mappaPadriFigli.get(k);
            for (Mapping Figli : listaFigliAggregati) {
                if (sceltaPadre == val1Padre) {
                    Figli.sScelta = Figli.val1;
                } else {
                    Figli.sScelta = Figli.val2;
                }
                if (Figli.sNomeAccount == 'Z_MacroArea__c') {
                    SelectedRegion = Figli.sScelta;
                }
            } // fine for listaFigliAggregati
        } // fine for CampiPadre
    }
    public void CreaCaso() {
        Case ticket = new Case();
        ticket.Status = Cost.Caso_Status_Chiuso;
        ticket.Origin = Cost.Caso_Origin_ServAut;
        ticket.Z_Caso_Oggetto__c = Cost.Deduplica;
        ticket.Z_Caso_Servizio__c = Cost.Caso_Servizio_AnagCli;
        ticket.AccountId = ClientePrimario.Id;
        insert ticket;
    }
    public void CambiaIntestazione() {

        String IntQuery1 = 'Select Z_IDCliente__c From Account Where Id =: accIdPar1';
        Account accInt1 = Database.query(IntQuery1);
        Intestazione1Agg = accInt1.Z_IDCliente__c;
        if (accIdPar2 != '' && accIdPar2 != null) {
            String IntQuery2 = 'Select Z_IDCliente__c From Account Where Id =: accIdPar2';
            Account accInt2 = Database.query(IntQuery2);
            Intestazione2Agg = accInt2.Z_IDCliente__c;
        }
    }
    
    public void InoltraBO() { 
        a3 = [SELECT Id, Z_ClienteOriginale__c, Duplicati_BO__c FROM Account WHERE Id = :accIdPar1];

        if (a3.Z_ClienteOriginale__c != null) {
            a3.Duplicati_BO__c = true;
            update a3;
        }
        if (accIdPar2 != null) {
            a4 = [SELECT Id, Z_ClienteOriginale__c, Duplicati_BO__c FROM Account WHERE Id = :accIdPar2];
            if (a4.Z_ClienteOriginale__c != null) {
                a4.Duplicati_BO__c = true;
                update a4;
            }
        }
        if (accIdPar2 == null) {
            Lead lead2 = new Lead();
            lead2 = [SELECT Id, Z_ClienteOriginale__c, Duplicati_BO__c FROM Lead WHERE Id = :leadIdPar];
            if (lead2.Z_ClienteOriginale__c != null) {
                lead2.Duplicati_BO__c = true;
                update lead2;
            }
        }
        if (bCreaCaso) {
            Case ticket = new Case();
            ticket.Status = 'Chiuso';
            ticket.Origin = 'Servizi automatici';
            ticket.Z_Caso_Oggetto__c = 'Inoltro BO';
            ticket.Z_Caso_Servizio__c = 'Anagrafica Clienti';
            ticket.AccountId = principale.sScelta;
            insert ticket;
        }
        bInoltrato = true;

    }

    public void NonDoppio() {
        a3 = new Account();
        a3 = [SELECT Id, Z_ClienteOriginale__c, Z_Segnalatore__c FROM Account WHERE Id = :accIdPar1];
        a3.Z_ClienteOriginale__c = null;
        a3.Z_Segnalatore__c = null;
        update a3;

        if (accIdPar2 != null) {
            a4 = new Account();
            a4 = [SELECT Id, Z_ClienteOriginale__c, Z_Segnalatore__c FROM Account WHERE Id = :accIdPar2];
            a4.Z_ClienteOriginale__c = null;
            a4.Z_Segnalatore__c = null;
            update a4;
        }
        if (accIdPar2 == null) {
            Lead lead1 = new Lead();
            lead1 = [SELECT Id, Z_ClienteOriginale__c FROM Lead WHERE Id = :leadIdPar];
            lead1.Z_ClienteOriginale__c = null;
            update lead1;

        }
        if (bCreaCaso) {
            Case ticket = new Case();
            ticket.Status = 'Chiuso';
            ticket.Origin = 'Servizi automatici';
            ticket.Z_Caso_Oggetto__c = 'Non Doppio';
            ticket.Z_Caso_Servizio__c = 'Anagrafica Clienti';
            ticket.AccountId = principale.sScelta;
            insert ticket;
        }
        bSalvaSuccess = true;
    }

    public void SalvaNote() {
        update a5;
        bSalvaSuccess = true;
        bInoltrato = false;
    }

    //12/02/16 Ettore Scudo: Aggiungo la scelta della ragione sociale: (richiamato in creatabella e piccola modifica in SalvaAccount)
    // Modificato quindi anche Creatabella

    public void SelPrincipale() {
        principale = new Mapping();
        principale.selectable = !bPrimaryRO;
        principale.visible = true;

        principale.options = new List<SelectOption>();
        principale.sNomeLabel = Cost.Seleziona_Principale;
        principale.sNomeAccount = Cost.Seleziona_Principale;
        principale.sType = 'TEXT';
        principale.iOrder = 35;
        principale.val1 = '<BR>';
        principale.val2 = '<BR>';
        principale.sScelta = ClientePrimario.Id;

        listaTuttiCampi.add(principale);
        listaCampi.add(principale);

        principale.options.add(new SelectOption(a1.Id, principale.val1));
        if (a2 != null) {
            principale.options.add(new SelectOption(a2.Id, principale.val2));
        } else {
            principale.options.add(new SelectOption(l.Id, principale.val2));
        }
    }
}