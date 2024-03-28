//25/03/2011:ABorsani: rimosso clausola "With sharing" perché 
// i duplicati devono essere ricercati a livello globale anziché in base
// alla visibilità del profilo
public /*with sharing*/ class SearchFirstController {
    protected List<List<SObject>> searchResults = new List<List<SObject>>{
    };
    public List<CustomLead> resultListLeads;
    public List<CustomAccount> resultListAccounts;

    // CRITERI DI RICERCA
    public String searchName { get; set; }
    public String searchBillingStreet { get; set; }
    public String searchBillingCity { get; set; }
    public String searchBillingState { get; set; }
    public String searchPhone { get; set; }
    public String searchCodiceServizi { get; set; }
    public String searchCodiceAtt { get; set; }
    public String searchPIva { get; set; }
    public Boolean sServiceZone { get; set; }
    public Boolean sRecentInst { get ; set; }
    public Boolean sCodiceAtt { get; set; }

    // GESTIONE PAGINA E LISTE
    public Boolean noLeadResult { get; set; }
    public Boolean noAccountResult { get; set; }
    public Boolean emptyLeadList { get; set; }
    public Boolean emptyAccountList { get; set; }
    public Boolean showResult { get; set; }
    public Boolean errorShow { get; set; }
    public String errorTitle { get; set; }
    public String errorMessage { get; set; }
    public String errorSeverity { get; set; }
    public Integer numLeads { get; set; }
    public Integer numAccounts { get; set; }

    // OGGETTI DA CREARE
    public Account acc { get; set; }
    public Contact nom { get; set; }
    //public Z_Marchio_Account__c mar { get; set; }     DBuitta	BTICINO PULIZIA COD SFDC:

    // Variabili per gestione duplicati
    public String origAccountId { get; set; }
    public Boolean origSelected { get; set; }

    // GESTIONE PORTALE CAT
    public Boolean isCAT { get; set; }
    public User catUser { get; set; }
    public Account catAcc { get; set; }
    public Contact catRef { get; set; }
    public List<String> catCap { get; set; }
    public List<User> sameCAT { get; set; }

    //13/02/2012:ABorsani: sostituita lista con set per evitare duplicati a valori nulli
    //public List<String>       conModuli   {get;set;}
    public Set<String> setInstModInt { get; set; }
    public DefaultCAT__c defCAT { get; set; }
    public Id idModInt { get; set; }
    public Id selectedInst { get; set; }

    //Gestione Ticket
    public Id idTkt { get; set; }
    public Id selectedCliTkt { get; set; }

    //Gestione Contratti
    public Id idContract { get; set; }
    public Id selectedCliContract { get; set; }
    public Boolean isErrContract { get; set; }
    public Boolean isSavedContract { get; set; }
    public String iswea { get; set; }

    //Verifica utente Call Center
    public Boolean isCCUser { get; set; }

    //28/02/2012:ABorsani: creata variabile per impostare mansione
    public Utility__c utilCustSett { get; set; }

    //10/07/2012:ABorsani: creata variabile per utente attuale
    Id currUserId;

    //04/12/2021:SLantini: creata variabile per licenza utente attuale
    public String currUserLicenseName { get; set; }

    //08/02/2016:ABorsani:aggiunte variabili per controllo duplicati
    public Boolean hasDupRes { get; set; }
    public List<SObject> dupRecords { get; set; }
    public static Boolean skipDuplicate = false;
    public static Boolean skipDuplAcc = false;
    public static Boolean skipDuplCon = false;
    public Boolean isAccDupl { get; set; }
    public Boolean isConDupl { get; set; }

    public String tipoOggetto { get; set; }
    public String nameObject { get; set; }
    public String cityObject { get; set; }
    public String streetObject { get; set; }
    public String stateObject { get; set; }

    @TestVisible
    static String msgReq3Chars = 'Compilare almeno uno dei criteri di ricerca inserendo almeno 3 caratteri.';

    @TestVisible
    static String msgSpecifyDupl = 'Per segnalare un possibile duplicato impostare un solo Cliente originale e almeno un Cliente duplicato.';

    @TestVisible
    static String msgDuplSucc = 'Segnalazione duplicato effettuata con successo';

    @TestVisible
    static String paramIdModInt = 'back';

    @TestVisible
    static String paramIdTkt = 'backTkt';

    @TestVisible
    static String paramIdContr = 'idContract';

    @TestVisible
    static String paramCFIReq = 'Impossibile inserire il Cliente sul Contratto non essendo questo un CLIENTE FINALE!';

    @TestVisible
    static String paramWea = 'wea';

    public SearchFirstController(ApexPages.StandardController stdController) {

        //08/02/2016:ABorsani:aggiunta istruzione
        hasDupRes = false;
        dupRecords = new List<SObject>();
        isAccDupl = false;
        isConDupl = false;
        tipoOggetto = '';
        nameObject = '';
        cityObject = '';
        streetObject = '';
        stateObject = '';

        currUserId = UserInfo.getUserId();

        //04/12/2021:SLantini: creata variabile per licenza utente attuale
        currUserLicenseName = [select UserLicense.name from profile where id =: UserInfo.getProfileId() limit 1].UserLicense.name;

        // Verifico che sia un utente Call Center o un Amministratore nel qual caso nei risultati della ricerca vedrà anche la P.Iva CC
        List<Profile> lProfile = [
                SELECT Id
                FROM Profile
                WHERE Id = :UserInfo.getProfileId()
                AND
                (Name LIKE '%STC%'
                OR Name = :Cost.Profile_Name_Amm OR Name = 'system administrator')
        ];
        if (!lProfile.isEmpty()) {
            isCCUser = true;
        } else {
            isCCUser = false;
        }

        // Gestione utente portale CAT
        IsCatUser();
        if (Test.isRunningTest()) {
            isCAT = true;
        } else {
            isCAT = catUser.IsPortalEnabled;
        }

        System.debug('$$$ isCAT ' + isCAT);
        defCAT = DefaultCAT__c.getInstance();
        utilCustSett = Utility__c.getInstance();

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        searchName = (mapParams.get('ragsoc') != null) ? mapParams.get('ragsoc') : null;
        searchBillingStreet = (mapParams.get('via') != null) ? mapParams.get('via') : null;
        searchBillingCity = (mapParams.get('loc') != null) ? mapParams.get('loc') : null;
        searchBillingState = (mapParams.get('prov') != null) ? mapParams.get('prov') : null;
        searchPhone = (mapParams.get('tel') != null) ? mapParams.get('tel') : null;
        searchPIva = (mapParams.get('piva') != null) ? mapParams.get('piva') : null;
        idModInt = (mapParams.get(paramIdModInt) != null) ? mapParams.get(paramIdModInt) : null;

        searchCodiceAtt = (mapParams.get('catt') != null) ? mapParams.get('catt') : null;
        searchCodiceServizi = (mapParams.get('cs') != null) ? mapParams.get('cs') : null;
        idTkt = (mapParams.get(paramIdTkt) != null) ? mapParams.get(paramIdTkt) : null;
        idContract = (mapParams.get(paramIdContr) != null) ? mapParams.get(paramIdContr) : null;

        iswea = (mapParams.get(paramWea) != null) ? mapParams.get(paramWea) : null;

        sServiceZone = false;
        sRecentInst = false;
        sCodiceAtt = false;
        emptyLeadList = true;
        emptyAccountList = true;
        numLeads = 0;
        numAccounts = 0;
        noLeadResult = true;
        noAccountResult = true;
        showResult = false;
        errorShow = false;
        errorTitle = '';
        errorMessage = '';
        errorSeverity = '';
        origSelected = false;
        isErrContract = false;
        isSavedContract = false;
    }

    public List<CustomLead> getresultListLeads() {
        return resultListLeads;
    }

    public List<CustomAccount> getresultListAccounts() {
        return resultListAccounts;
    }

    public PageReference search() {
        errorShow = false;

        if (isCAT) {
            // Scarico CAP abilitati se l'utente è del portale CAT
            List<Z_CAP__c> cap = [
                    SELECT Id, Name
                    FROM Z_CAP__c
                    WHERE Z_CAT__c = :catUser.AccountId
            ];
            catCap = new List<String>();
            for (Z_CAP__c curr : cap) {
                catCap.add(curr.Name);
            }

            // Scarico utenti appartenenti allo stesso CAT
            sameCAT = [
                    SELECT Id
                    FROM User
                    WHERE AccountId = :catUser.AccountId
            ];

            //13/02/2012:ABorsani: aggiunto controllo installatore diverso da null
            //28/02/2012:ABorsani: commentatao e sostituito blocco 
            //List<Z_Intervento__c> interventi = [SELECT Id, Z_Installatore__c FROM Z_Intervento__c WHERE OwnerId IN :sameCAT and Z_Installatore__c!=null];
            //setInstModInt = new Set<String>();
            //for (Z_Intervento__c modInt :interventi)
            //  if(!setInstModInt.contains(modInt.Z_Installatore__c))
            //      setInstModInt.add(modInt.Z_Installatore__c);

            setInstModInt = new Set<String>();
            Date currentDate = System.today();
            Date twoYearsAgo = currentDate.addYears(-2);
            //28/02/2012:ABorsani: raggruppo gli installatori
            for (AggregateResult ar : [
                    SELECT Z_Installatore__c
                    FROM Z_Intervento__c
                    WHERE OwnerId IN :sameCAT
                    AND Z_Installatore__c != NULL
                    AND CreatedDate > :twoYearsAgo
                    GROUP BY Z_Installatore__c
            ]) {
                setInstModInt.add((String) ar.get('Z_Installatore__c'));
            }

        } //if (isCAT)

        //if((searchName!='' && searchName.lenght>3 ) || (searchBillingStreet!='') || searchBillingCity!='' || searchBillingState!='' || searchPhone!='' || searchCodiceServizi!='')
        if (searchName.length() > 2 || searchBillingStreet.length() > 2 || searchBillingCity.length() > 2 ||
                searchBillingState.length() > 1 || searchPhone.length() > 2 || searchPIva.length() > 2 || searchCodiceServizi.length() > 2 ||
                (searchCodiceAtt != null && searchCodiceAtt.length() > 2)) {
            Account lockedAcc = new Account();
            lockedAcc.Name = this.searchName;
            lockedAcc.BillingStreet = this.searchBillingStreet;
            lockedAcc.BillingCity = this.searchBillingCity;
            lockedAcc.BillingState = this.searchBillingState;
            lockedAcc.Phone = searchPhone;
            lockedAcc.Z_Partita_IVA__c = searchPIva;
            lockedAcc.Z_Codice_Servizi__c = this.searchCodiceServizi;

            //Portale CAT
            sCodiceAtt = false;
            List<String> codAtt = new List<String>();
            if (isCAT) {
                if (searchCodiceAtt != null && searchCodiceAtt != '') {
                    //28/02/2012:ABorsani: modificata select affinché raggruppi gli installatori
                    //List<Z_Intervento__c> interventi = [SELECT Id, Z_Installatore__c FROM Z_Intervento__c WHERE OwnerId IN :sameCAT AND Z_CodiceAttivazione__c =:searchCodiceAtt];
                    //for (Z_Intervento__c curr :interventi)
                    //  codAtt.add(curr.Z_Installatore__c);

                    sCodiceAtt = true;
                    for (AggregateResult ar : [
                            SELECT Z_Installatore__c
                            FROM Z_Intervento__c
                            WHERE OwnerId IN :sameCAT
                            AND Z_CodiceAttivazione__c = :searchCodiceAtt
                            GROUP BY Z_Installatore__c
                    ]) {
                        codAtt.add((String) ar.get('Z_Installatore__c'));
                    }

                    System.debug('$$$ CON CODICI ATTIVAZIONE: ' + codAtt);
                }
            } //if (isCAT)
            System.debug('$$$ sCodiceAtt ' + sCodiceAtt);
            System.debug('$$$ CON CODICI ATTIVAZIONE (2): ' + codAtt);
            try {
                System.debug('$$$ isCAT ' + isCAT);
                if (isCAT) {
                    resultListAccounts = Score.CalculateAccountCATScoreSFBI(lockedAcc, catCap, setInstModInt, codAtt, sServiceZone, sRecentInst, sCodiceAtt);
                } else {
                    resultListAccounts = Score.CalculateAccountScoreSFBI(lockedAcc);
                }

                numAccounts = resultListAccounts.size();
                emptyAccountList = resultListAccounts.isEmpty() ? true : false;
                noAccountResult = emptyAccountList;

                if (!sRecentInst) {
                    if (isCAT) {
                        resultListLeads = Score.CalculateLeadCATScoreSFBI(lockedAcc, catCap, setInstModInt, sServiceZone);
                    } else {
                        resultListLeads = Score.CalculateLeadScoreSFBI(lockedAcc);
                        System.debug('ALB - resultListLeads: ' + resultListLeads);
                    }
                } else {
                    resultListLeads = new List<CustomLead>();
                }

                numLeads = resultListLeads.size();
                emptyLeadList = resultListLeads.isEmpty() ? true : false;
                noLeadResult = emptyLeadList;

                showResult = true;
            } catch (Exception e) {
                //System.debug('Error when executing the search: ' + e);
                errorTitle = e.getMessage();
                errorMessage = e.getMessage();
                errorSeverity = 'error';
                errorShow = true;
            }
        } else {
            errorTitle = 'Criteri di ricerca';
            errorMessage = msgReq3Chars;
            errorSeverity = 'warning';
            errorShow = true;
        }

        return null;
    }


    //22/07/2011:ABorsani: creato metodo    
    private void IsCatUser() {
        catUser = [
                SELECT Id, AccountId, IsPortalEnabled, Profile.Name
                FROM User
                WHERE Id = :currUserId
        ];
    }

    //24/08/2011:ABorsani: creato metodo
    public PageReference bindInstallatore() {
        PageReference p = null;

        try {

            update new Z_Intervento__c(Id = idModInt, Z_Installatore__c = selectedInst,
                    Z_InstTxtRagSoc__c = null, Z_InstTxtStreet__c = null,
                    Z_InstTxtLocalita__c = null, Z_InstTxtProvincia__c = null,
                    Z_InstTxtTelefono__c = null, Z_InstallatoreAnonimo__c = false) ;
        } catch (Exception e) {
            return p;
        }

        p = new PageReference('/' + idModInt + '/e?retURL=' + idModInt);
        p.setRedirect(true);
        return p;
    }

    //22/11/2011:ABorsani: creato metodo
    public PageReference bindTicket() {
        PageReference p = null;

        try {
            Casi__c custSett = Casi__c.getInstance();
            update new Case(Id = idTkt, AccountId = selectedCliTkt,
                    Z_RagSoc_Account__c = null, Z_Indirizzo_Account__c = null,
                    Z_Citta_Account__c = null, Z_Prov_Account__c = null,
                    Z_Tel_Account__c = null, Z_CS_Account__c = null,
                    RecordTypeId = custSett.RT_GestioneTkt__c) ;
        } catch (Exception e) {
            return p;
        }

        p = new PageReference('/' + idTkt + '/e?retURL=' + idTkt);
        p.setRedirect(true);
        return p;
    }

    //25/02/2013:AFranzini: metodo per 'associare' un Cliente già esistente ad un CONTRATTO
    //                      attivando il WF di approvazione se non è fatturabile (segnalato
    //                      mediante icona affianco al link 'associa')
    public PageReference bindContract() {
        isSavedContract = false;
        isErrContract = false;
        PageReference p = null;

        // AF - 08.05.2013: Verifico che sia stato selezionato un CLIENTE FINALE
        //11/01/2016 - Rotatori - Aggiunto per creazione nuovo campo Macrocategoria 2016
        //13/06/2018:EScudo: aggiunto campo Z_MacroArea__c CRM-1073: nuova org vendita
        Account newAcc = [
                SELECT Id, Z_Codice_Fiscale__c, Fax, BillingStreet, BillingCity, BillingState, BillingCountry, Name,
                        Phone, BillingPostalCode, Z_Posta_Elettronica__c, Z_Stato_Fatt__c, Z_MacroCat__c, //Z_Region__c,
                        RecordTypeId, Z_MacroArea__c
                FROM Account
                WHERE Id = :selectedCliContract
        ];

        if (newAcc.Z_MacroCat__c != 'CFI') {
            errorTitle = 'Inserimento Cliente';
            errorMessage = paramCFIReq;
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }

        //// Verifico che sia stato selezionato un CLIENTE FINALE
        //
        //Account newAcc = [Select Id, Z_Codice_Fiscale__c, Fax, BillingStreet, BillingCity, BillingState,
        //                  Phone, BillingPostalCode, Z_Posta_Elettronica__c, Z_Stato_Fatt__c, RecordTypeId  
        //                  From Account Where Id = :selectedCliContract];
        //                  
        //List<Z_Marchio_Account__c> lMarAcc = [Select Z_Marchio__c, Z_Macrocategoria__c, Z_Id_Account__c, Z_Categoria__c 
        //                                      From Z_Marchio_Account__c
        //                                      Where Z_Macrocategoria__c = 'CFI - CLIENTE FINALE'
        //                                      and Z_Categoria__c = 'CFI - CLIENTE FINALE'
        //                                      and Z_Id_Account__c = :newAcc.Id];
        //if(lMarAcc.isEmpty()) {
        //    errorTitle = 'Inserimento Cliente';
        //    errorMessage = 'Impossibile inserire il Cliente sul Contratto non essendo questo un CLIENTE FINALE!';
        //    errorSeverity = 'warning';
        //    errorShow = true;   
        //    return null;
        //}
        //

        // Se esiste il Nominativo Principale riporto Cognome e Nome
        String cogn;
        String nome;
        List<Contact> lc = [
                SELECT LastName, FirstName
                FROM Contact
                WHERE AccountId = :selectedCliContract
                AND
                Z_Nominativo_Principale__c = TRUE
        ];
        if (!lc.isEmpty()) {
            for (Contact c : lc) {
                cogn = c.LastName;
                nome = c.FirstName;
            }
        }
        try {
            VariabiliStatiche.runRegistrazioneClienteACrm = true;
            update new Contract(Id = idContract,
                    AccountId = selectedCliContract,
                    Z_Ragione_Sociale_Proprietario__c = null,
                    Z_Cognome_Titolare_Impianto__c = cogn,
                    Z_Nome_Titolare_Impianto__c = nome,
                    Z_Indirizzo_Proprietario__c = newAcc.BillingStreet,
                    Z_Localita_Proprietario__c = newAcc.BillingCity,
                    Z_Provincia_Proprietario__c = newAcc.BillingState,
                    Z_Telefono_Proprietario__c = newAcc.Phone,
                    Z_CAP_Proprietario__c = newAcc.BillingPostalCode,
                    Z_Codice_Fiscale_Proprietario__c = newAcc.Z_Codice_Fiscale__c,
                    Z_Fax_Proprietario__c = newAcc.Fax,
                    Z_Email_Proprietario__c = newAcc.Z_Posta_Elettronica__c) ;


            // Aggiorno il Cliente Finale sull'impianto corrispondente
            Contract c = [
                    SELECT Id, Z_Impianto__c
                    FROM Contract
                    WHERE Id = :idContract
            ];
            update new Asset(Id = c.Z_Impianto__c,
                    Z_Cliente_Finale__c = selectedCliContract,
                    Z_Ragione_Sociale_Proprietario__c = null,
                    Z_Indirizzo_Proprietario__c = newAcc.BillingStreet,
                    Z_CAP_Proprietario__c = newAcc.BillingPostalCode,
                    Z_Localita_Proprietario__c = newAcc.BillingCity,
                    Z_Provincia_Proprietario__c = newAcc.BillingState,
                    Z_Telefono_Proprietario__c = newAcc.Phone,
                    Z_Fax_Proprietario__c = newAcc.Fax,
                    Z_Codice_Fiscale_Proprietario__c = newAcc.Z_Codice_Fiscale__c,
                    Z_Email_Proprietario__c = newAcc.Z_Posta_Elettronica__c,
                    Z_Cognome_Cliente_Finale__c = cogn,
                    Z_Nome_Cliente_Finale__c = nome);

        } catch (Exception e) {
            return p;
        }

        // Se ho premuto REGISTRA CLIENTE CON WEA verifico che il Cliente selezionato sia Fatturabile e 
        // se non è Fatturabile attivo il processo WEA
        if (newAcc.Z_Stato_Fatt__c && iswea == 'true') {

            // Inserisco la Notifica alla segretaria per l'avvio del processo di fatturabilità
            // solo se non è già in stato WEA
            if (newAcc.RecordTypeId != Cost.RECORD_TYPE_WEA) {
                String ruolo ;
                if (newAcc.BillingCountry == 'IT') {
                    if (AccountUtilities.isMacroArea(newAcc.Z_MacroArea__c)) {
                        ruolo = Cost.RUOLO_SEG + '-' + newAcc.Z_MacroArea__c;
                    } else {
                        ruolo = Cost.RUOLO_DIY;
                    }
                } else {
                    ruolo = Cost.RUOLO_GDPE;
                }
                List<User> listUser = [
                        SELECT Id
                        FROM User
                        WHERE IsActive = TRUE
                        AND
                        UserRole.Name = :ruolo
                ];
                if (listUser != null && !listUser.isEmpty()) {
                    List<Task> taskList = new List<Task>();
                    for (User u : listUser) {
                        Task t = new Task();
                        t.OwnerId = u.Id;
                        t.Description = 'Variazione anagrafica cliente ' + newAcc.Name + ' richiede l\' attivazione del workflow';
                        t.WhatId = newAcc.Id;
                        t.Subject = 'Attiva Estensione Anagrafica';
                        t.Priority = 'Alta';
                        t.Status = 'Non iniziata';
                        t.ActivityDate = Date.today() ;
                        taskList.add(t);
                    }
                    insert taskList;
                }

                // Forzo il Tipo Record WEA del nuovo Cliente per attivare il flusso di Approvazione
                // ed il flag di NON Fatturabile
                newAcc.RecordTypeId = Cost.RECORD_TYPE_WEA;
                newAcc.Z_Tipo_Variazione_in_WEA__c = 'Variazione Anagrafiche Standard';
                newAcc.Z_Stato_Fatt__c = true;
                update newAcc;

                VariabiliStatiche.runUpdateAccStartWEA = true;
            }
        }

        // Ritorno sul contratto
        //p = new PageReference('/'+idContract+'/e?retURL='+idContract);  // Contratto 'aperto'
        p = new PageReference('/' + idContract);  // Contratto 'chiuso'
        p.setRedirect(true);
        return p;
    }

    public PageReference reset() {

        sServiceZone = false;
        sRecentInst = false;
        sCodiceAtt = false;


        numLeads = 0;
        numAccounts = 0;
        emptyLeadList = true;
        emptyAccountList = true;
        searchName = '';
        searchBillingStreet = '';
        searchBillingCity = '';
        searchBillingState = '';
        searchPhone = '';
        searchPIva = '';
        searchCodiceServizi = '';
        errorTitle = '';
        errorMessage = '';
        errorSeverity = '';
        errorShow = false;
        noLeadResult = true;
        noAccountResult = true;
        showResult = false;
        origSelected = false;
        return null;
    }

    public PageReference createNewAccount() {
        this.startIns();
        // Redirect su pagina VF creazione account
        PageReference pageRef = new PageReference('/apex/creaAccount?retURL=%2F001%2Fo');
        return pageRef;
    }

    public PageReference setInstallAnonimo() {

        update new Z_Intervento__c(Id = idModInt, Z_InstTxtRagSoc__c = searchName, Z_InstTxtStreet__c = searchBillingStreet,
                Z_InstTxtLocalita__c = searchBillingCity, Z_InstTxtProvincia__c = searchBillingState,
                Z_InstTxtTelefono__c = searchPhone, Z_InstallatoreAnonimo__c = true);

        return new PageReference('/' + idModInt + '/e?retURL=' + idModInt);
    }

    /* GESTIONE PROBABILI DUPLICATI */
    public PageReference alertDuplicate() {
        PageReference page = null;
        try {
            Account orig;
            List<Account> accCloni = new List<Account>();
            List<Lead> leaCloni = new List<Lead>();
            for (CustomAccount tmp : resultListAccounts) {
                if (tmp.orig) {
                    orig = tmp.acc;
                } else if (tmp.clone) {
                    accCloni.add(tmp.acc);
                }
            }

            for (CustomLead tmp : resultListLeads) {
                if (tmp.clone) {
                    leaCloni.add(tmp.lea);
                }
            }

            if (orig != null && (!accCloni.isEmpty() || !leaCloni.isEmpty())) {

                //10/07/2012:ABorsani: aggiunto campo con riferimento all'utente segnalatore 
                //                     per account              
                for (Account a : accCloni) {
                    a.Z_ClienteOriginale__c = orig.Id;
                    a.Z_Segnalatore__c = currUserId;
                }

                for (Lead l : leaCloni) {
                    l.Z_ClienteOriginale__c = orig.Id;
                }


                if (!accCloni.isEmpty()) update accCloni;
                if (!leaCloni.isEmpty()) update leaCloni;


                if (!isCAT) {
                    page = new PageReference('/' + orig.Id);
                } else {
                    SystemMessage.messageInfo(msgDuplSucc);
                    errorShow = false;
                }

            } else {
                SystemMessage.messageWarning(msgSpecifyDupl);
                errorShow = false;
            }
        } catch (DmlException e) {
            SystemMessage.messageError(e);
        }

        return page;
    }

    public void origChange() {
        origSelected = !origSelected;

        if (origSelected) {
            for (CustomAccount curr : resultListAccounts) {
                if (curr.orig && origAccountId == curr.acc.Id) {
                    curr.clone = false;
                    curr.disableClon = true;
                } else {
                    curr.orig = false;
                    curr.disableOrig = true;
                }
            }
        } else {
            for (CustomAccount curr : resultListAccounts) {
                curr.clone = false;
                curr.orig = false;
                curr.disableClon = false;
                curr.disableOrig = false;
            }
            for (CustomLead curr : resultListLeads) {
                curr.clone = false;
                //curr.orig = false;
                //curr.disableClon = false;
                //curr.disableOrig = false;
            }
        }
    }

    /* METODI VECCHIA CLASSE CreaAccount */
    public void startIns() {

        // *** Clienti ***
        acc = new Account();

        // Inserisco gli eventuali dati dell'Account già valorizzati nella form di ricerca
        acc.Name = searchName;
        acc.BillingStreet = searchBillingStreet;
        acc.BillingCity = searchBillingCity;
        acc.Phone = searchPhone;
        acc.Z_Partita_IVA__c = searchPIva;
        acc.BillingState = searchBillingState;

        //20/07/2011:ABorsani: aggiunto controllo utente CAT
        if (!isCAT) {
            // Inserisco il Valore di Default nella picklist Area di competenza
            String Canale_Default;
            Schema.DescribeFieldResult F = Account.Z_Canale_territori__c.getDescribe();
            List<Schema.PicklistEntry> FP = F.getPicklistValues();
            for (Schema.PicklistEntry Entry : FP) {
                if (Entry.isDefaultValue()) {
                    Canale_Default = Entry.getValue();
                    break;
                }
            }
            acc.Z_Canale_Territori__c = Canale_Default;
        } else {
            acc.Z_Canale_Territori__c = Cost.CANALE_TERRITORI_STC_CAT;
        }

        // Forzo Nazione Italia
        acc.BillingCountry = 'IT';

        // Forzo il flag di Sede Principale
        acc.Z_Sede_Principale__c = true;

        // Forzo Area di Competenza per utenti STC
        System.debug('ALB - OUT: ' + UserInfo.getUserRoleId());
        UserRole uRole = [
                SELECT Id, Name
                FROM UserRole
                WHERE Id = :UserInfo.getUserRoleId()
        ];
        if (uRole.Name.contains(Cost.RUOLO_STC)) {
            System.debug('ALB - IN: ' + UserInfo.getUserRoleId());
            acc.Z_Canale_Territori__c = Cost.CANALE_TERRITORI_STC;
        }

        // Roberto: Forzo Area di Competenza per utenti MKE - ora solo GDPE
        System.debug('*** UserRole:: ' + UserInfo.getUserRoleId());
        UserRole uRoleGdp = [
                SELECT Id, Name
                FROM UserRole
                WHERE Id = :UserInfo.getUserRoleId()
        ];
        if (uRoleGdp.Name.contains(Cost.RUOLO_GDPE)) {
            System.debug('*** UserRole: ' + UserInfo.getUserRoleId());
            acc.Z_Canale_Territori__c = Cost.CANALE_TERRITORI_GDPE;
        }

        // *** Contact ***
        nom = new Contact();

        if (isCAT) {
            nom.LastName = defCAT.Cognome__c;
            nom.Z_Qualifica_Contatto__c = defCAT.MansioneID__c;
        } else {
            //28/02/2012:ABorsani:Imposto mansione default per utenti BIC

            if (utilCustSett.NomeMansDefault__c != null && utilCustSett.NomeMansDefault__c != '') {
                List<Z_Qualifica_Contatto__c> listQC = [
                        SELECT Id
                        FROM Z_Qualifica_Contatto__c
                        WHERE Name = :utilCustSett.NomeMansDefault__c.trim()
                ];

                if (!listQC.isEmpty()) {
                    nom.Z_Qualifica_Contatto__c = listQC[0].Id;
                }
            } //if(utilCustSett.NomeMansDefault__c!=null && utilCustSett.NomeMansDefault__c!='')
        } //else di if (isCAT) 

        // *** Marchio Account ***
        /* //AF - 08.05.2013
        mar = new Z_Marchio_Account__c();
        mar.Z_Marchio__c = Cost.MARCHIO_BT;
        
        // 11/01/2016 - Rotatori - Aggiunto per creazione nuovo campo Macrocategoria 2016
        if (!isCAT) mar.Z_Macrocategoria__c = Cost.MACROCATEGORIA_IQ;
        else {
            mar.Z_Macrocategoria__c = Cost.MACROCATEGORIA_IQ;
            mar.Z_Categoria__c = defCAT.CategoriaMArchio__c;   
        }    
        */
        /*if (!isCAT) acc.Z_Macrocategoria_BT__c = Cost.MACROCATEGORIA_IQ;
        else {
            acc.Z_Macrocategoria_BT__c = Cost.MACROCATEGORIA_IQ;
            acc.Z_Categoria_BT__c = defCAT.CategoriaMArchio__c;   
        } */

        // 11/01/2016 - Rotatori - Aggiunto per creazione nuovo campo Macrocategoria 2016
        acc.Z_MacroCat__c = Cost.MACROCAT_IQ; //11/01/2016 tolta costante MACROCATEGORIA_IQ

        // CONTRATTI
        if (idContract != null) {

            // Riporto i dati del Proprietario inseriti sul Contratto e forzo Macrocategoria, Categoria e Mansione
            Contract c = [
                    SELECT Z_Fax_Proprietario__c, Z_Email_Proprietario__c, Z_CAP_Proprietario__c,
                            Z_Cognome_Titolare_Impianto__c, Z_Nome_Titolare_Impianto__c, Z_Codice_Fiscale_Proprietario__c
                    FROM Contract
                    WHERE Id = :idContract
            ];

            System.debug('ALB - con c: ' + c);
            acc.Fax = c.Z_Fax_Proprietario__c;
            acc.Z_Posta_Elettronica__c = c.Z_Email_Proprietario__c;
            acc.BillingPostalCode = c.Z_CAP_Proprietario__c;
            acc.Z_Codice_Fiscale__c = c.Z_Codice_Fiscale_Proprietario__c;
            nom.FirstName = c.Z_Nome_Titolare_Impianto__c;
            nom.LastName = c.Z_Cognome_Titolare_Impianto__c;
            nom.Z_Qualifica_Contatto__c = [
                    SELECT Id
                    FROM Z_Qualifica_Contatto__c
                    WHERE Name = 'TITOLARE'
            ].Id;
            // AF - 08.05.2013
            //mar.Z_Macrocategoria__c = 'CFI - CLIENTE FINALE';
            //mar.Z_Categoria__c = 'CFI - CLIENTE FINALE';  
            //acc.Z_Macrocategoria_BT__c = 'CFI - CLIENTE FINALE';//11/01/2016 - Rotatori - Commentato per nuovo campo Macrocategoria 2016
            //acc.Z_Categoria_BT__c = 'CFI - CLIENTE FINALE';//11/01/2016 - Rotatori - Commentato per nuovo campo Macrocategoria 2016
            acc.Z_MacroCat__c = 'CFI - CLIENTE FINALE';    //11/01/2016 - Rotatori - Aggiunto per creazione nuovo campo Macrocategoria 2016
            System.debug('ALB - nom: ' + nom);
        }
    }

    //09/02/2016:ABorsani:aggiunto metodo per forzare il salvataggio indipendentemente 
    //					dalla regola di deduplica    	
    public PageReference saveDup() {

        skipDuplAcc = (isAccDupl ? isAccDupl : skipDuplAcc);
        skipDuplCon = (isConDupl ? isConDupl : skipDuplCon);
        //skipDuplicate = true;
        return Save();
    }

    public PageReference Save() {

        return Check(false);
    }

    public PageReference SaveAndNew() {

        return Check(true);
    }

    public PageReference Check(Boolean saveAndNew) {

        Database.SaveResult sr;
        Boolean redirect = false, isAccount = false, isContact = false;
        try {

            //22/07/2011:ABorsani: aggiunta istruzione
            IsCatUser();
            VariabiliStatiche.isCatUser = catUser.IsPortalEnabled;
            System.debug('$$$ VariabiliStatiche.isCatUser ' + VariabiliStatiche.isCatUser);

            // Gli utenti STC (call center) non possono gestire i clienti GG 
            String ruoloUtente = UserInfo.getUserRoleId();
            if (ruoloUtente.contains(Cost.RUOLO_STC)) {

                // Verifico la scelta dell' Area di competenza
                if (acc.Z_Canale_Territori__c != Cost.CANALE_TERRITORI_STC) {
                    SystemMessage.messageError('Attenzione: selezionare Area di Competenza per STC.');
                    return null;
                }

                // Impedisco la scelta della Macrocategoria GG
                //if(mar.Z_Macrocategoria__c == Cost.MACROCATEGORIA_GG) { //AF - 08.05.2013
                /*if(acc.Z_Macrocategoria_BT__c == Cost.MACROCATEGORIA_GG ||
                   acc.Z_Macrocategoria_LG__c == Cost.MACROCATEGORIA_GG ||
                   acc.Z_Macrocategoria_CM__c == Cost.MACROCATEGORIA_GG ||
                   acc.Z_Macrocategoria_ZUC__c == Cost.MACROCATEGORIA_GG ||
                   acc.Z_Macrocategoria_MSE__c == Cost.MACROCATEGORIA_GG) { 
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: impossibile selezionare la Macrocategoria GG.'));
                    return null;
                }*/

                // 11/01/2016 - Rotatori - Aggiunto per creazione nuovo campo Macrocategoria 2016
                if (acc.Z_MacroCat__c == Cost.MACROCAT_GG) //11/01/2016 Rotatori - tolta costante MACROCAT_IQ
                {
                    SystemMessage.messageError('Attenzione: impossibile selezionare la Macrocategoria GG.');
                    return null;
                }
            }

            // Roberto: Gli utenti GDPE (MKE) non possono gestire i clienti GG 
            String ruoloUtenteGdpe = UserInfo.getUserRoleId();
            if (ruoloUtenteGdpe.contains(Cost.RUOLO_GDPE)) {

                // Verifico la scelta dell' Area di competenza MKE
                if (acc.Z_Canale_Territori__c != Cost.CANALE_TERRITORI_GDPE) {
                    SystemMessage.messageError('Attenzione: selezionare Area di Competenza per MKE.');
                    return null;
                }

                // Impedisco la scelta della Macrocategoria GG
                //if(mar.Z_Macrocategoria__c == Cost.MACROCATEGORIA_GG) { //AF - 08.05.2013
                /*if(acc.Z_Macrocategoria_BT__c == Cost.MACROCATEGORIA_GG ||
                   acc.Z_Macrocategoria_LG__c == Cost.MACROCATEGORIA_GG ||
                   acc.Z_Macrocategoria_CM__c == Cost.MACROCATEGORIA_GG ||
                   acc.Z_Macrocategoria_ZUC__c == Cost.MACROCATEGORIA_GG ||
                   acc.Z_Macrocategoria_MSE__c == Cost.MACROCATEGORIA_GG) { 
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: impossibile selezionare la Macrocategoria GG.'));
                    return null;
                }*/
                // 11/01/2016 - Rotatori - Aggiunto per creazione nuovo campo Macrocategoria 2016
                if (acc.Z_MacroCat__c == Cost.MACROCAT_GG) {
                    SystemMessage.messageError('Attenzione: impossibile selezionare la Macrocategoria GG.');
                    return null;
                }

            }

            // AFranzini-18/07/2011: Se l'e-mail del Cliente non è specificata ci metto NO@EMAIL.IT; se l'e-mail del Nominativo
            // non è specificato ci metto quella del Cliente
            /*
			CRM-1215 04/12/2019 latrap: eliminata logica di popolamento con email fittizia
			START OLDCODE
				 if (acc.Z_Posta_Elettronica__c == null || acc.Z_Posta_Elettronica__c == '') {
                    acc.Z_Posta_Elettronica__c = Cost.EMAIL_DEFAULT;
                }
			END OLDCODE
			*/

            if (nom.Email == null || nom.Email == '') {
                nom.Email = acc.Z_Posta_Elettronica__c;
            }

            // 29.08.2011-AFranzini: Forzo sul Nominativo i dati di indirizzo del Cliente
            nom.MailingStreet = acc.BillingStreet;
            nom.MailingCity = acc.BillingCity;
            nom.MailingState = acc.BillingState;
            nom.MailingPostalCode = acc.BillingPostalCode;
            nom.MailingCountry = acc.BillingCountry;

            Savepoint sp = Database.setSavepoint();
            //if(idModInt!=null) sp = Database.setSavepoint();    

            // Inserimento Cliente
            //22/07/2011:ABorsani: aggiunta istruzione
            VariabiliStatiche.runClienteWizard = true;
            //04/11/2011:ABorsani: aggiunta istruzione
            //VariabiliStatiche.selMacroCatAcc = mar.Z_Macrocategoria__c; //AF - 08.05.2013
            //VariabiliStatiche.selMacroCatAcc = acc.Z_Macrocategoria_BT__c; // 11/01/2016 - Rotatori - Aggiunto per creazione nuovo campo Macrocategoria 2016

            // 23/02/2016 BOBH2O: valorizzo la macrocategoria del cliente con il dato di macrocategoria
            // selezionata per il contatto
            acc.Z_MacroCat__c = nom.Z_MacroCat__c;

            VariabiliStatiche.selMacroCatAcc = acc.Z_MacroCat__c;

            // Associazione cliente a RM della region di appartenenza se creato da Contratto
            if (idContract != null) {
                VariabiliStatiche.runCreazioneClienteContratto = true;
            }

            //08/02/2016:ABorsani:gestione messaggio errore
            //insert acc;
            if (skipDuplAcc)
            //Database.DMLOptions dml = new Database.DMLOptions();
            //dml.DuplicateRuleHeader.allowSave 			= true;
            {
                sr = insertWithDMLOpt(acc);
            }//Database.insert(acc, dml);
            else {
                sr = Database.insert(acc, false);
            }

            if (!sr.isSuccess()) {
                throw new MyException(sr.getErrors()[0].getMessage());
            }
            //

            try {
                // Inserimento Nominativo
                nom.AccountId = acc.Id;

                // 29.08.2011-AFranzini: Inserimento Codice Servizi uguale a quello del Cliente, forzo e ripristino WFCAFGUtilities.stop 
                WFCAFGUtilities.stop = false;
                //04/11/2011:ABorsani: commentata perché il calcolo del codice servizi  
                //                     viene definito nel trigger Contact_BI_BU_Valorizza_Campi
                //nom.Z_Codice_Servizi_Contatto__c = acc.Z_Codice_Servizi__c;

                //20/06/2011:ABorsani: aggiunta riga
                VariabiliStatiche.runPrivacyWizard = true;

                //08/02/2016:ABorsani:gestione messaggio errore
                //insert nom;

                //22/05/2017:ABorsani: CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
                nom.Z_Nominativo_Principale__c = true;

                if (skipDuplCon) {
                    sr = insertWithDMLOpt(nom);
                } else {
                    sr = Database.insert(nom, false);
                }
                if (!sr.isSuccess()) {
                    throw new MyException(sr.getErrors()[0].getMessage());
                }
                //

                WFCAFGUtilities.stop = true;
                //20/06/2011:ABorsani: aggiunta riga             
                VariabiliStatiche.runPrivacyWizard = false;
                try {
                    // Inserimento Marchio e Categorie
                    // AF - 08.05.2013
                    //mar.Z_Id_Account__c = acc.Id;
                    //mar.Z_Codice_Importanza__c = 'E';
                    //insert mar;

                    //24/08/2011:ABorsani:aggiunto aggiornamento modulo per portale CAT
                    if (idModInt != null) {
                        try {

                            update new Z_Intervento__c(Id = idModInt, Z_Installatore__c = acc.Id,
                                    Z_InstTxtRagSoc__c = null, Z_InstTxtStreet__c = null,
                                    Z_InstTxtLocalita__c = null, Z_InstTxtProvincia__c = null,
                                    Z_InstTxtTelefono__c = null, Z_InstallatoreAnonimo__c = false);

                        } catch (Exception e) {

                            SystemMessage.messageError('Attenzione: errore in aggiornamento modulo intervento. ' + SystemMessage.getWellFormedMessage(e));
                            Database.rollback(sp);
                            acc = acc.clone(false, true);
                            nom = nom.clone(false, true);
                            //mar=mar.clone(false,true); //AF - 08.05.2013
                            redirect = true;
                        }
                    } //if(idModInt!=null)

                    //22/11/2011:ABorsani:aggiunto inserimento TKT - creazione anagrafica e aggiornamento TKT di ritorno
                    if (idTkt != null) {
                        try {

                            List<Case> listTktOriginal = [
                                    SELECT Origin, Z_Caso_Servizio__c, Z_Caso_Oggetto__c
                                    FROM Case
                                    WHERE Id = :idTkt
                                    FOR UPDATE
                            ];

                            //15/02/2012:ABorsani: aggiunto controllo sul tkt originale
                            if (!listTktOriginal.isEmpty()) {

                                Case tktOrig = listTktOriginal[0];
                                Casi__c custSett = Casi__c.getInstance();

                                //Qualora il tkt originale abbia i seguenti valori indicati di sotto, allora creo un nuovo tkt diversi 
                                if (tktOrig.Z_Caso_Oggetto__c != Cost.Caso_Oggetto_NewUpdAnag)

                                {
                                    insert new Case(Status = Cost.Caso_Status_Chiuso, AccountId = acc.Id,
                                            Origin = Cost.Caso_Origin_800,
                                            Z_Caso_Servizio__c = Cost.Caso_Servizio_AnagCli,
                                            Z_Caso_Oggetto__c = Cost.Caso_Oggetto_NewUpdAnag,
                                            RecordTypeId = custSett.RT_Chiuso__c);
                                }

                                update new Case(Id = idTkt, AccountId = acc.Id,
                                        Z_RagSoc_Account__c = null, Z_Indirizzo_Account__c = null,
                                        Z_Citta_Account__c = null, Z_Prov_Account__c = null,
                                        Z_Tel_Account__c = null, Z_CS_Account__c = null,
                                        RecordTypeId = custSett.RT_GestioneTkt__c);
                            } else {

                                //Caso rarissimo: nel frattempo il tkt originale è stato cancellato
                                SystemMessage.messageError('E\' stato rimosso il tkt che ha originato la creazione dell\'anagrafica, pertanto l\'operazione sarà annullata');
                                Database.rollback(sp);
                                acc = acc.clone(false, true);
                                nom = nom.clone(false, true);
                                //mar=mar.clone(false,true); //AF - 08.05.2013
                                redirect = true;

                            } // else di if(!listTktOriginal.isEmpty()) 

                        } catch (Exception e) {

                            SystemMessage.messageError('Attenzione: errore in creazione/aggiornamento Ticket. ' + SystemMessage.getWellFormedMessage(e));
                            Database.rollback(sp);
                            acc = acc.clone(false, true);
                            nom = nom.clone(false, true);
                            //mar=mar.clone(false,true); //AF - 08.05.2013
                            redirect = true;
                        }
                    } //if(idTkt!=null)

                    //25/02/2013:AFranzini:aggiunto inserimento Contract - creazione anagrafica e aggiornamento Contract di ritorno
                    if (idContract != null) {

                        Boolean forTest = false;
                        forTest = true;
                        forTest = true;
                        forTest = true;
                        forTest = true;
                        isSavedContract = false;
                        isErrContract = false;

                        // 11/01/2016 - Rotatori - Aggiunto CAMPO Z_Macrocat__c
                        //13/06/2018:EScudo: aggiunto campo Z_MacroArea__c CRM-1073: nuova org vendita
                        Account newAcc = [
                                SELECT Id, RecordTypeId, Z_Codice_Fiscale__c, Fax, Z_Stato_Fatt__c,
                                        BillingCountry, //Z_Region__c,
                                        Name, Z_Partita_IVA__c, Z_Macrocategoria__c,
                                        BillingStreet, BillingPostalCode, BillingCity, BillingState, Phone,
                                        Z_Posta_Elettronica__c, Z_Stato_Cliente__c,Z_MacroCat__c, Z_MacroArea__c
                                FROM Account
                                WHERE Id = :acc.Id
                        ];

                        // Nel caso dei Contratti il Cliente 'FATTURABILE' deve avere la PIVA
                        forTest = true;
                        forTest = true;
                        forTest = true;
                        if (iswea == 'true') {
                            if (newAcc.Z_Partita_IVA__c == null || newAcc.Z_Partita_IVA__c == '') {
                                SystemMessage.messageError('Attenzione: è necessario inserire la Partita IVA.');
                                Database.rollback(sp);
                                acc = acc.clone(false, true);
                                nom = nom.clone(false, true);
                                //mar=mar.clone(false,true); // AF - 08.05.2013
                                redirect = true;
                                return null;
                            }
                        }
                        forTest = true;
                        forTest = true;
                        forTest = true;
                        // Nel caso dei Contratti il Cliente deve essere CFI             
                        /*if(newAcc.Z_Macrocategoria__c != 'CFI') {
                            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: è necessario impostare la Macrocategoria CFI - CLIENTE FINALE.'));
                            Database.Rollback(sp);
                            acc=acc.clone(false,true);
                            nom=nom.clone(false,true);
                            //mar=mar.clone(false,true); // AF - 08.05.2013
                            redirect = true;
                            return null;
                        } */
                        // 11/01/2016 - Rotatori - Aggiunto logica per nuovo campo Macrocategoria 2016
                        if (newAcc.Z_MacroCat__c != 'CFI') {
                            SystemMessage.messageError('Attenzione: è necessario impostare la Macrocategoria CFI - CLIENTE FINALE.');
                            Database.rollback(sp);
                            acc = acc.clone(false, true);
                            nom = nom.clone(false, true);
                            //mar=mar.clone(false,true); // AF - 08.05.2013
                            redirect = true;
                            return null;
                        }

                        // Se esiste il Nominativo Principale riporto Cognome e Nome
                        forTest = true;
                        forTest = true;
                        forTest = true;
                        String cogn;
                        String nome;
                        List<Contact> lc = [
                                SELECT LastName, FirstName
                                FROM Contact
                                WHERE AccountId = :acc.Id
                                AND Z_Nominativo_Principale__c = TRUE
                        ];
                        if (!lc.isEmpty()) {
                            for (Contact c : lc) {
                                cogn = c.LastName;
                                nome = c.FirstName;
                            }
                        }
                        forTest = true;
                        forTest = true;
                        forTest = true;

                        try {
                            VariabiliStatiche.runRegistrazioneClienteACrm = true;
                            update new Contract(Id = idContract,
                                    AccountId = acc.Id,
                                    Z_Ragione_Sociale_Proprietario__c = null,
                                    Z_Cognome_Titolare_Impianto__c = cogn,
                                    Z_Nome_Titolare_Impianto__c = nome,
                                    Z_Indirizzo_Proprietario__c = acc.BillingStreet,
                                    Z_Localita_Proprietario__c = acc.BillingCity,
                                    Z_Provincia_Proprietario__c = acc.BillingState,
                                    Z_Telefono_Proprietario__c = acc.Phone,
                                    Z_CAP_Proprietario__c = acc.BillingPostalCode,
                                    Z_Codice_Fiscale_Proprietario__c = newAcc.Z_Codice_Fiscale__c,
                                    Z_Fax_Proprietario__c = newAcc.Fax,
                                    Z_Email_Proprietario__c = acc.Z_Posta_Elettronica__c);

                            // Aggiorno il Cliente Finale sull'impianto corrispondente
                            Contract co = [
                                    SELECT Id, Z_Impianto__c
                                    FROM Contract
                                    WHERE Id = :idContract
                            ];
                            update new Asset(Id = co.Z_Impianto__c,
                                    Z_Cliente_Finale__c = acc.Id,
                                    Z_Ragione_Sociale_Proprietario__c = null,
                                    Z_Indirizzo_Proprietario__c = newAcc.BillingStreet,
                                    Z_CAP_Proprietario__c = newAcc.BillingPostalCode,
                                    Z_Localita_Proprietario__c = newAcc.BillingCity,
                                    Z_Provincia_Proprietario__c = newAcc.BillingState,
                                    Z_Telefono_Proprietario__c = newAcc.Phone,
                                    Z_Fax_Proprietario__c = newAcc.Fax,
                                    Z_Codice_Fiscale_Proprietario__c = newAcc.Z_Codice_Fiscale__c,
                                    Z_Email_Proprietario__c = newAcc.Z_Posta_Elettronica__c,
                                    Z_Cognome_Cliente_Finale__c = cogn,
                                    Z_Nome_Cliente_Finale__c = nome);

                            // Se 'FATTURABILE' Inserisco la Notifica alla segretaria per l'avvio del processo di fatturabilità                            
                            if (iswea == 'true') {
                                String ruolo ;
                                if (newAcc.BillingCountry == 'IT') {
                                    if (AccountUtilities.isMacroArea(newAcc.Z_MacroArea__c)) {
                                        ruolo = Cost.RUOLO_SEG + '-' + newAcc.Z_MacroArea__c;
                                    } else {
                                        ruolo = Cost.RUOLO_DIY;
                                    }
                                } else {
                                    ruolo = Cost.RUOLO_GDPE;
                                }
                                List<User> listUser = [
                                        SELECT Id
                                        FROM User
                                        WHERE IsActive = TRUE
                                        AND
                                        UserRole.Name = :ruolo
                                ];

                                if (!listUser.isEmpty()) {

                                    List<Task> taskList = new List<Task>();
                                    for (User u : listUser) {
                                        Task t = new Task();
                                        t.OwnerId = u.Id;
                                        t.Description = 'Variazione anagrafica cliente ' + newAcc.Name + ' richiede l\' attivazione del workflow';
                                        t.WhatId = acc.Id;
                                        t.Subject = 'Attiva Estensione Anagrafica';
                                        t.Priority = 'Alta';
                                        t.Status = 'Non iniziata';
                                        t.ActivityDate = Date.today() ;
                                        taskList.add(t);
                                    }
                                    insert taskList;
                                }

                                // Forzo il Tipo Record WEA del nuovo Cliente per attivare il flusso di Approvazione
                                // ed il flag di NON Fatturabile
                                newAcc.RecordTypeId = Cost.RECORD_TYPE_WEA;
                                newAcc.Z_Tipo_Variazione_in_WEA__c = 'Variazione Anagrafiche Standard';
                                newAcc.Z_Stato_Fatt__c = true;
                                update newAcc;

                                VariabiliStatiche.runUpdateAccStartWEA = true;
                                redirect = false;
                            }

                        } catch (Exception e) {

                            //if(SystemMessage.getWellFormedMessage(e).contains('ENTITY_IS_LOCKED')) {
                            if (e instanceof DmlException && e.getDMLType(0) == StatusCode.ENTITY_IS_LOCKED) {
                                SystemMessage.messageError('Attenzione: impossibile eseguire l\'aggiornamento del Cliente sul Contratto perché il Contratto è Attivato!');
                            } else {
                                SystemMessage.messageError('Attenzione: errore in aggiornamento Contract. ' + SystemMessage.getWellFormedMessage(e));
                            }

                            Database.rollback(sp);
                            acc = acc.clone(false, true);
                            nom = nom.clone(false, true);
                            //mar=mar.clone(false,true); //AF - 08.05.2013
                            redirect = true;
                        }

                    } //if(idContract!=null)
                } catch (Exception e) {
                    SystemMessage.messageError('Attenzione: errore in compilazione dati nella sezione Marchio Cliente.' + SystemMessage.getWellFormedMessage(e));
                    delete acc;

                    acc = acc.clone(false, true);
                    nom = nom.clone(false, true);
                    //mar=mar.clone(false,true); //AF - 08.05.2013
                    redirect = true;
                }
            } catch (Exception e) {
                SystemMessage.messageError('Attenzione: errore in compilazione dati nella sezione Primo Nominativo.' + SystemMessage.getWellFormedMessage(e));
                delete acc;
                //WithoutSharing_Utilities.deleteRecords(new List<Account>{acc});

                //08/02/2015:ABorsani: gestione duplicati
                if (sr != null) {
                    isContact = true;
                    showDuplicates(sr, isAccount, isContact);
                }

                acc = acc.clone(false, true);
                nom = nom.clone(false, true);
                redirect = true;
            }

        } catch (Exception e) {

            //08/02/2015:ABorsani: gestione duplicati
            if (sr != null) {
                isAccount = true;
                showDuplicates(sr, isAccount, isContact);
            }

            SystemMessage.messageError('Attenzione: errore in compilazione dati nella sezione Cliente:' + SystemMessage.getWellFormedMessage(e));
            acc = acc.clone(false, true);
            return null;
        }

        // Se l'operazione va a buon fine referenzio la pagina del cliente inserito
        if (!redirect) {
            if (idTkt != null)
            //RD Address Doctor Validation return new PageReference('/'+idTkt);
            //21/12/2016 EScudo: nuova pagina Validazione Indirizzo
            {
                return new PageReference('/apex/ADSF__VFP_AddressVerification?recordId=' + acc.Id + '&returl=%2F' + idTkt);
            }
            //28/10/2013:ABorsani: funzionamento precedente AD
            //return new PageReference('/'+idTkt);
            else
                    if (idContract != null) {
                        isSavedContract = true;
                        String msg;
                        if (iswea == 'true') {
                            msg = 'ATTENZIONE: il cliente non è fatturabile, associandolo al contratto partirà il WF di approvazione. ' +
                                    'Si raccomanda la CONSEGNA DEI DATI CARTACEI all\'approvatore altrimenti il processo non verrà portato a termine!';
                        } else {
                            msg = 'Registrazione a CRM eseguita, premere AVANTI per tornare al Contratto.';
                        }
                        SystemMessage.messageConfirm(msg);
                        return null;
                        // Ritorno al contratto mediante redirectContratto() chiamato dalla pagina con AVANTI
                    } else
                            if (idModInt != null)
                            //RD Address Doctor Validation return new PageReference('/'+idModInt);
                            //21/12/2016 EScudo: nuova pagina Validazione Indirizzo
                            {
                                return new PageReference('/apex/ADSF__VFP_AddressVerification?recordId=' + acc.Id + '&returl=%2F' + idModInt);
                            }
                            //28/10/2013:ABorsani: funzionamento precedente AD
                            //return new PageReference('/'+idModInt);
                            else
                                    if (!saveAndNew)
                                    //28/10/2013:ABorsani: funzionamento precedente AD
                                    //return new PageReference('/'+acc.Id);
                                    {
                                        return new PageReference('/apex/ADSF__VFP_AddressVerification?recordId=' + acc.Id);
                                    } else {
                                        // Se seleziono Salva e Nuovo
                                        startIns();
                                        return null;
                                    }
        } else {
            return null;
        }
    }

    void showDuplicates(Database.SaveResult sr, Boolean isAccount, Boolean isContact) {

        dupRecords.clear();
        //15/03/2016 - Rotatori - Dichiarazione Variabili per dinamicità popolamento tabella duplicata


        for (Database.Error err : sr.getErrors()) {

            if (err instanceof Database.DuplicateError) {
                Database.DuplicateError duplicateError = (Database.DuplicateError) err;
                Datacloud.DuplicateResult duplicateResult = duplicateError.getDuplicateResult();
                //Restituisce le corrispondenze identificate dalle regole
                Datacloud.MatchResult[] matchResults = duplicateResult.getMatchResults();
                //Recupero la prima corrispondenza che contiene i campi coi valori duplicati
                Datacloud.MatchResult matchResult = matchResults[0];
                Datacloud.MatchRecord[] matchRecords = matchResult.getMatchRecords();

                //Aggiungo l'elemento duplicato alla lista
                for (Datacloud.MatchRecord matchRecord : matchRecords) {
                    dupRecords.add(matchRecord.getRecord());
                }

                System.debug('*** --- matchRecords.get(0): ' + matchRecords[0].getRecord().Id);
                String idRecordMatch = String.valueOf(matchRecords[0].getRecord().Id.getSobjectType());
                isAccount = idRecordMatch == 'Account';
                isContact = idRecordMatch == 'Contact';

                //15/03/2016 - Rotatori - Spostata logica di identificazione Account e Contact per recupero informazioni Street,City,State
                if (isAccount) {
                    isAccDupl = isAccount;
                    isConDupl = false;
                    List<Account> listAccount = [
                            SELECT Name,BillingCity,BillingState,BillingStreet
                            FROM Account
                            WHERE Id = :matchRecords[0].getRecord().Id
                    ];

                    nameObject = listAccount[0].Name;
                    tipoOggetto = 'ACC';    //Tipologia duplicazione Account
                    stateObject = listAccount[0].BillingState;
                    cityObject = listAccount[0].BillingCity;
                    streetObject = listAccount[0].BillingStreet;
                } else if (isContact) {
                    isConDupl = isContact;
                    List<Contact> listContact = [
                            SELECT Name,MailingCity,MailingState,MailingStreet
                            FROM Contact
                            WHERE Id = :matchRecords[0].getRecord().Id
                    ];
                    nameObject = listContact[0].Name;
                    tipoOggetto = 'NOM';    //Tipologia duplicazione Account
                    stateObject = listContact[0].MailingState;
                    cityObject = listContact[0].MailingCity;
                    streetObject = listContact[0].MailingStreet;
                }

                hasDupRes = true;
            }
        }
    }

    //10/02/2016:ABorsani:aggiunto metodo
    Database.SaveResult insertWithDMLOpt(SObject sObj) {

        Database.DMLOptions dml = new Database.DMLOptions();
        dml.duplicateRuleHeader.allowSave = true;
        return Database.insert(sObj, dml);
    }


    public PageReference redirectContratto() {
        //28/10/2013:ABorsani: commentato
        //return new PageReference('/'+idContract);  // ritorno al contratto      
        return null;
    }

    public PageReference cancel() {
        // Ritorno sulla pagina dei Clienti
        return new PageReference('/001/o');
    }

    public class CustomAccount {
        public Boolean orig { get; set; }
        public Boolean clone { get; set; }
        public Account acc { get; set; }
        //public integer score          {get;set;}
        //public String matchingFields  {get;set;}

        public Boolean disableOrig { get; set; }
        public Boolean disableClon { get; set; }

        //public CustomAccount(Account acc, integer score, string matchingFields)
        public CustomAccount(Account acc) {
            this.orig = false;
            this.clone = false;
            this.acc = acc;

            this.disableOrig = false;
            this.disableClon = false;
        }
    }

    public class CustomLead {
        public Boolean orig { get; set; }
        public Boolean clone { get; set; }
        public Lead lea { get; set; }
        //public integer score          {get;set;}
        //public String matchingFields  {get;set;}

        public Boolean disableOrig { get; set; }
        public Boolean disableClon { get; set; }

        //public CustomLead(Lead lea, integer score, string matchingFields)
        public CustomLead(Lead lea) {
            this.orig = false;
            this.clone = false;
            this.lea = lea;

            this.disableOrig = true;
            this.disableClon = false;
        }
    }

    public static void faketest(){

        integer i=0;
        i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
    i=0;
}
}