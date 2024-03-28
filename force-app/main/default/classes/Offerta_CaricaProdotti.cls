/**
*   Autore:         Francesco Galimberti
*   Data creazione: 25/06/2012
*   Descrizione:    Effettua il caricamento dei prodotti da file    
*
*   Modifica:       30/08/2012:ABorsani:gestione caricamento file YouDiagram
*                   03/09/2012:ABorsani:gestione raggruppamento gruppo/squadra
*                   11/01/2013:ABorsani:caricamento prodotti di tipo variante
*                   24/01/2013:ABorsani: campi prezzi listino GG da valorizzare sulle righe offerta 
*                   11/07/2013:ABorsani: utilizzato il campo Z_NON_BT_LG__c al posto del prefisso CT- 
*                                        per individuare gli articoli appartenenti al listino fornitori.
*
**/
public class Offerta_CaricaProdotti {


    //Objects
    public Document document { get; set; }
    public Z_Offerta__c offertaCtrl { get; set; }
    public transient List<Z_Gruppo_offerta__c> gruppoOfferta { get; set; }
    //public                Z_RichiestaPreventivo__c        RichPrev            {get; set;}
    public Z_Configuration_File__c config { get; set; }
    List<Z_Configuration_File__c> vConf;

    //Variables
    public Boolean isSelected { get; set; }
    public List<SelectOption> sistemiSelectables { get; set; }
    public String gruppoText { get; set; }
    public String gruppoDescr { get; set; }
    public String sistemaSelected { get; set; }

    Map<String, String> mCampiRigaOfferta;

    //05/09/2017:ABorsani:aggiunto per CRM-793:Configurazione Import nuovo file da tipre con campi per nuovo pricing
    Map<String, String> mCampiGrpOff;
    //
    Map<String, String> mCampiArtTest;

    //Chiave: nome oggetto
    //Valore: Mappa con
    //      Chiave: nome campo
    //      Valore: tipo campo
    Map<String, Map<String, String>> mCampiAllObject = new Map<String, Map<String, String>>();

    Set<String> setGroupName = new Set<String>();
    Set<String> setProdCode = new Set<String>();
    Set<String> setCodTipre = new Set<String>();

    //Mappa composta da <nome gruppo>,<lista righe offerta>
    Map<String, List<Z_RigaOfferta__c>> mapGroupRigaOff;

    //Mappa composta da <codice prodotto>,<lista righe offerta>
    Map<String, List<Z_RigaOfferta__c>> mapProdCodeRigaOff;

    //Mappa composta da <codice tipre>,<lista righe offerta>
    Map<String, List<Z_RigaOfferta__c>> mapCodTipreRigaOff;

    //Mappa composta da <codice prodotto>,<lista articoli testaletto>
    Map<String, List<Z_ArticoloTestaletto__c>> mapProdCodeArtTest;

    //Mappa composta da <nome gruppo>,<lista articoli testaletto>
    Map<String, List<Z_ArticoloTestaletto__c>> mapGroupArtTest;

    //05/09/2017:ABorsani:aggiunta per CRM-793:Configurazione Import nuovo file da tipre con campi per nuovo pricing
    Map<String, Z_Gruppo_offerta__c> mapGrpFields;
    //

    String idOff;
    enum groupBy {
        Personalizzata, Squadra
    }

    //Gestione Gruppo/Linea
    public String groupBySelected { get; set; }
    public List<SelectOption> groupByListSelOpt { get; set; }
    public Boolean isGroupByGruppo { get; set; }
    public List<SelectOption> currentGroupList { get; set; }
    //public String               grouppoText               {get;set;}
    public Z_Gruppo_offerta__c newGrpOff { get; set; }
    public String currentGroupSelected { get; set; }
    public Boolean isNewgroup { get; set; }

    public Prodotto__c prodCS { get; set; }
    String codProdFornitoriFile;

    //Z_Listino__c  ListExtGG;
    //Pricebook2        PbListinoGG;
    //boolean           isListinoGG;

    Z_Listino__c ListExtGG, estListinoFornit;
    Pricebook2 PbListinoGG, pbFornit;
    Boolean isListinoGG;

    List<Id> listListini, listEstList;
    List<SObject> listsObjs = new List<SObject>();

    public Boolean isQMC { get; set; }
    public String OffertaTipoQuadri { get; set; }

    String lastGrp { get; set; }

    //COSTRUTTORE
    public Offerta_CaricaProdotti(ApexPages.StandardController stdCtrl) {

        try {
            isSelected = true;
            newGrpOff = new Z_Gruppo_offerta__c();
            isQMC = false;
            prodCS = Prodotto__c.getInstance();

            if (prodCS.Z_CodProdFornitoriFile__c != null) {
                codProdFornitoriFile = prodCS.Z_CodProdFornitoriFile__c;
            }

            isListinoGG = false;
            listListini = new List<Id>();
            listEstList = new List<Id>();

            OffertaTipoQuadri = Cost.RP_SISTEMA_QUADRI;

            //Id dell'offerta in corso
            //String
            idOff = stdCtrl.getId();//Apexpages.currentPage().getParameters().get('idOff');

            //Picklist per il sistema da cui proviene il file
            sistemiSelectables = new List<SelectOption>();
            sistemiSelectables.add(new SelectOption('', '[SELEZIONA]'));


            groupByListSelOpt = new List<SelectOption>();
            groupByListSelOpt.add(new SelectOption('' + groupBy.Personalizzata, '' + groupBy.Personalizzata));
            groupByListSelOpt.add(new SelectOption('' + groupBy.Squadra, '' + groupBy.Squadra));
            groupBySelected = '' + groupBy.Personalizzata;
            isGroupByGruppo = true;

            currentGroupList = new List<SelectOption>();

            if (idOff != null) {

                //Query su tutti i campi dell'offerta + i gruppi associati
                String queryOff = getAllfieldsQuery('Z_Offerta__c', false);
                /*String queryOffGr = getAllfieldsQuery('Z_Gruppo_offerta__c',false);*/

                //18/11/2015:ABorsani:aggiunto campo Z_ListinoGG__r.Name
                /*queryOff +=', ('+queryOffGr+' from Gruppi_offerta__r),Z_Listino__r.Name, '+
                                'Z_ListinoGG__r.Name,'+
                                'Opportunity__r.Vendita_Diretta__c from Z_Offerta__c';*/
                queryOff += ', Z_Listino__r.Name, Z_ListinoGG__r.Name, Opportunity__r.Vendita_Diretta__c from Z_Offerta__c';
                queryOff += ' where id=\'' + idOff + '\'';
                System.debug('### queryOff: ' + queryOff);
                List<Z_Offerta__c> voff = Database.query(queryOff);

                if (!voff.isEmpty()) {

                    //Offerta in corso
                    offertaCtrl = voff[0];

                    String queryOffGr = getAllfieldsQuery('Z_Gruppo_offerta__c', false);
                    queryOffGr += ' from Z_Gruppo_offerta__c where Z_Offerta__c =\'' + offertaCtrl.Id + '\'';
                    System.debug('### queryOffGr: ' + queryOffGr);
                    gruppoOfferta = Database.query(queryOffGr);

                    //30/01/2013:ABorsani: commentata e sostituita nella query sull'offerta
                    //RichPrev = [Select Id, Z_MonoSistema__c
                    //          from Z_RichiestaPreventivo__c
                    //          where Id =:offerta.Z_Richiesta_Preventivo__c ];

                    //06/12/2012:ABorsani: gestione elenco di selezione gruppi esistenti
                    isNewgroup = true;
                    System.debug('Exception: prima dell if');
                    /*if(!offertaCtrl.Gruppi_offerta__r.isEmpty()){*/
                    if (!gruppoOfferta.isEmpty()) {
                        System.debug('Exception: prima del for');
                        /*for(Z_Gruppo_offerta__c go: offertaCtrl.Gruppi_offerta__r)*/
                        for (Z_Gruppo_offerta__c go : gruppoOfferta) {
                            currentGroupList.add(new SelectOption(go.Name, go.Name));
                        }
                        System.debug('Exception: dopo del for');
                        currentGroupList.add(0, new SelectOption('', 'Nuovo'));

                    } //if(!off.Gruppi_offerta__r.isEmpty())

                    //26/07/2012:ABorsani:controllo che il listino sia stato specificato
                    if (offertaCtrl.Z_Listino__c == null) {
                        SystemMessage.messageError('E\' necessario indicare il listino all\'interno della scheda offerta.'); return;
                    }

                    //24/01/2013:ABorsani: recupero listino GG per valorizzare successivamente
                    //                      i prezzi sulla riga
                    //13/11/2015:ABorsani:aggiunto campo Z_Listino_GG_Correlato__c
                    //Recupero il listino di riferimento
                    //Ciclo eseguito 1 sola volta
                    for (Z_Listino__c listino : [
                            SELECT Name, Z_Listino__c
                            FROM Z_Listino__c
                            WHERE Id = :offertaCtrl.Z_Listino__c
                    ]) {

                        isListinoGG = listino.Name.startsWith(Cost.LISTINO_GG);
                        listListini.add(listino.Z_Listino__c);
                        listEstList.add(offertaCtrl.Z_Listino__c);
                    }

                    /*
                        //24/01/2013:ABorsani: recupero listino GG per valorizzare successivamente
                        //                      i prezzi sulla riga
                        if(!isListinoGG){

                            if(!Offerta_Utils.RecuperaListinoGG(listsObjs))
                                return;
                            else{

                                //Estraggo il listino standard GG e la sua estensione
                                for(sObject sObj: listsObjs)
                                    if(sObj instanceOf Pricebook2){

                                        PbListinoGG = (Pricebook2)sObj;
                                        listListini.add(PbListinoGG.Id);
                                    }else
                                        if(sObj instanceOf Z_Listino__c){
                                            ListExtGG = (Z_Listino__c) sObj;
                                            listEstList.add(ListExtGG.Id);
                                        }
                            }
                        } //if(!isListinoGG)
                        else
                            if(!Offerta_Utils.checkListinoGGAttivo()){
                                SystemMessage.messageError('Non e\' attivo o non esiste il listino GG. Contattare l\'amministratore di sistema.');
                                return;
                            }*/

                    //13/11/2015:ABorsani:si utilizza il listino GG specificato sull'offerta o il default
                    Z_Listino__c estlistinoGG;
                    if (offertaCtrl.Z_ListinoGG__c != null) {

                        Map<Id, Z_Listino__c> mapEstListGG = Offerta_Utils.RecuperaEstListino(new Set<String>{
                                offertaCtrl.Z_ListinoGG__c
                        });
                        System.debug('$$$ mapEstListGG.keySet() ' + mapEstListGG.keySet() + ' - ' + offertaCtrl.Z_ListinoGG__c);
                        estlistinoGG = mapEstListGG.get(offertaCtrl.Z_ListinoGG__c);
                    } else
                    //Si utilizza il listino di default
                    //28/01/2016:ABorsani: recupero all'occorrenza il listino estero default
                    {
                        estlistinoGG = (offertaCtrl.Z_Tipo__c != Cost.RP_SISTEMA_CATALOGO_ESTERO ? Offerta.listinoDefGG : Offerta.listinoDefGGEstero);
                    }

                    if (estlistinoGG != null && estlistinoGG.Id != null) {

                        //Si verifica l'esistenza del listino std GG
                        List<Pricebook2> listStdGG = [
                                SELECT Id
                                FROM Pricebook2
                                WHERE Id = :estlistinoGG.Z_Listino__c
                        ];
                        if (!listStdGG.isEmpty()) {

                            listListini.add(listStdGG[0].Id);
                            listEstList.add(estlistinoGG.Id);
                        } else {
                            SystemMessage.messageError('Non e\' attivo o non esiste il listino GG. Contattare l\'amministratore di sistema.');return;
                        }
                    } else {
                        SystemMessage.messageError('Non e\' attivo o non esiste il listino GG. Contattare l\'amministratore di sistema.');return;
                    }
                    listsObjs.clear();

                    //Recupero il listino fornitori per prodotti che iniziano con un determinato
                    // prefisso
                    Offerta_Utils.RecuperaListinoFornitori(prodCS.Z_ListFornitori__c, listsObjs);
                    for (SObject sObj : listsObjs) {
                        if (sObj instanceof Pricebook2) {

                            pbFornit = (Pricebook2) sObj;
                            listListini.add(pbFornit.Id);
                        } else
                                if (sObj instanceof Z_Listino__c) {
                                    estListinoFornit = (Z_Listino__c) sObj;
                                    listEstList.add(estListinoFornit.Id);
                                }
                    }
                    listsObjs.clear();


                    //Query su tutte le configurazioni a sistema (non filtrate)
                    String qConf = getAllfieldsQuery('Z_Configuration_File__c', false);
                    String qConfDet = getAllfieldsQuery('Z_Configuration_Fields_Details__c', false);
                    qConf += ', (' + qConfDet + ' from Configurations_Fields_Details__r) from Z_Configuration_File__c';
                    System.debug('### qConf: ' + qConf);

                    vConf = Database.query(qConf);
                    System.debug('### vConf: ' + vConf + ' - offertaCtrl ' + offertaCtrl);
                    if (!vConf.isEmpty()) {
                        for (Z_Configuration_File__c cf : vConf) {
                            //Se trovo una configurazione disponibile per l'ente allora popolo il campo picklist
                            //del software tenico
                            if (cf.Z_Enti__c.contains(offertaCtrl.Z_Tipo__c)) {
                                sistemiSelectables.add(new SelectOption(cf.Id, cf.Z_SW_Tecnico__c));
                                //Popolo anche l'oggetto configuratore così nel caso fosse una sola la configurazione
                                //l'oggetto è già valorizzato. Diversamente sarà l'utente a definirlo tramite picklist
                                //infatti pià avanti questa variabile viene annullata nel caso di più configurazioni
                                config = cf;
                            }
                        }

                        //31/01/2013:ABorsani: creata variabile
                        Integer totSistemi = sistemiSelectables.size();
                        if (totSistemi == 2) {
                            sistemaSelected = sistemiSelectables[1].getValue();
                        } else {
                            config = null;

                            if (totSistemi == 1) {
                                SystemMessage.messageError('La tipologia di offerta non ha una configurazione di file di caricamento associata.');
                            }
                        }
                    }

                    //if(offerta.Z_Listino__c==null)
                    //  SystemMessage.messageError('E\' necessario indicare il listino all\'interno della scheda offerta.');

                } //if(!voff.isEmpty())
            } //if(idOff!=null)

            document = new Document();

        } catch (Exception e) {
            System.debug('line: ' + e.getLineNumber());SystemMessage.controllerError('Offerta_CaricaProdotti', e);
        }
    }

    //Funzione che ritorna una query con tutti i campi di un oggetto
    //se fromClouse è true viene aggiunta anche " from Sobject"
    private String getAllfieldsQuery(String sobj, Boolean fromClouse) {

        Schema.SObjectType sot = Schema.getGlobalDescribe().get(sobj);
        String retVal;

        if (sot != null) {

            String query = 'Select ';
            for (Schema.SObjectField campo : sot.getDescribe().fields.getMap().values()) {
                query += campo.getDescribe().getName() + ',';
            }

            query = query.substring(0, query.length() - 1);
            if (fromClouse) query += ' from ' + sobj + '';

            retVal = query;
        }

        return retVal;
    }

    //Restituisce la mappa <etichetta>- <nome fisico> sui campi dell'oggetto RigaOfferta e Gruppo Offerta
    public void initMapCampiRigaOfferta() {

        mCampiRigaOfferta = new Map<String, String>();
        Map<String, Schema.SObjectField> mappa = Schema.SObjectType.Z_RigaOfferta__c.fields.getMap();
        for (String k : mappa.keySet()) {
            mCampiRigaOfferta.put(mappa.get(k).getDescribe().getLabel(), k);
        }

        System.debug('### mCampiRigaOfferta: ' + mCampiRigaOfferta);

        //05/09/2017:ABorsani:aggiunto per CRM-793:Configurazione Import nuovo file da tipre con campi per nuovo pricing
        //Campi Gruppo Offerta
        mCampiGrpOff = new Map<String, String>();
        mappa = Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap();
        for (String k : mappa.keySet()) {
            mCampiGrpOff.put(mappa.get(k).getDescribe().getLabel(), k);
        }

        System.debug('### mCampiGrpOff: ' + mCampiGrpOff);
        //
    }

    //19/06/2013:ABorsani: creato metodo che restituisce la mappa <etichetta>- <nome fisico>
    //                  sui campi dell'oggetto Articolo Testaletto
    public void initMapCampArtTest() {

        mCampiArtTest = new Map<String, String>();
        Map<String, Schema.SObjectField> mappa = Schema.SObjectType.Z_ArticoloTestaletto__c.fields.getMap();
        for (String k : mappa.keySet()) {
            mCampiArtTest.put(mappa.get(k).getDescribe().getLabel(), k);
        }

    }

    public PageReference selectSoftware() {

        System.debug('### sistemaSelected: ' + sistemaSelected);
        if (sistemaSelected != null && sistemaSelected != '') {
            for (Z_Configuration_File__c cf : vConf) {
                if (sistemaSelected == cf.Id) {

                    config = cf;

                    if (cf.Z_RaggruppamentoSquadra__c) {
                        groupBySelected = '' + groupBy.Squadra;
                        isGroupByGruppo = false;
                        //system.debug('$$$$ groupBySelected: '+groupBySelected);
                    }

                    disableSquadraSelectOption(cf.Z_NoGroupBySquadra__c);
                }
            }
        } else {
            config = null;
        }

        return null;

    }

    void disableSquadraSelectOption(Boolean disableSquadra) {

        String groupBySquadra = groupBy.Squadra.name();
        for (SelectOption so : groupByListSelOpt) {
            if (so.getValue() == groupBySquadra) {
                so.setDisabled(disableSquadra);

                if (disableSquadra) {
                    isGroupByGruppo = disableSquadra; groupBySelected = groupBy.Personalizzata.name();
                }
                break;
            }
        }
    }

    //RPEPE 11/12/12 aggiunta del metodo per chiudere il preventivo di sistema e tornare alla richiesta preventivo
    /*
    public pageReference chiudiPreventivoSis(){

        PageReference retPage = new PageReference('/'+offertaCtrl.Z_Richiesta_Preventivo__c);
        String err = '';
        err = Offerta_Handler.CallApprovalProcess(idOff);

        system.debug('+++++++++++++++++++++err:  '+ err);

        if(err!=null && err!='')
            retPage = SystemMessage.messageError(err);

        return retPage;
    }
    */
    public Object formatValueField(String SObjectName, String fieldName, String value) {
        System.debug('### SObjectName: ' + SObjectName + ' ### fieldName: ' + fieldName + ' ### value: [' + value + ']');
        String tipo;
        Object val;

        if (mCampiAllObject.get(SObjectName) != null) {
            if (mCampiAllObject.get(SObjectName).get(fieldName) != null) {
                tipo = mCampiAllObject.get(SObjectName).get(fieldName);
            } else {
                Schema.SObjectField campo = Schema.getGlobalDescribe().get(SObjectName).getDescribe().fields.getMap().get(fieldName);
                if (campo != null) {
                    tipo = String.valueOf(campo.getDescribe().getSoapType()).toUpperCase();
                    mCampiAllObject.get(SObjectName).put(fieldName, tipo);
                }
            }
        } else {
            Map<String, String> mField = new Map<String, String>();
            Schema.SObjectField campo = Schema.getGlobalDescribe().get(SObjectName).getDescribe().fields.getMap().get(fieldName);
            if (campo != null) {
                tipo = String.valueOf(campo.getDescribe().getSoapType()).toUpperCase();
                mField.put(fieldName, tipo);
                mCampiAllObject.put(SObjectName, mField);
            }
        }

        if (value != null) {
            value = value.trim();
        }

        System.debug('$$$ tipo ' + tipo);

        //system.debug('### tipo: '+tipo);
        if (tipo == 'STRING') {
            val = String.valueOf(value).trim();
        } else if (tipo == 'DOUBLE') {

            if (value != '') {
                val = Decimal.valueOf(value.replace(',', '.'));
            }

        } else if (tipo == 'ID') {

            if (fieldName == 'z_gruppofferta__c') {
                val = String.valueOf(value);
            } else
                    if (fieldName == 'z_Prodotto__c') {

                        value = (config.Z_PrefissoArt__c != null && value != null && value != '' ? config.Z_PrefissoArt__c + value : value);
                        //if(value!=null && value!='')
                        //  setProdCode.add(value);
                        val = String.valueOf(value);
                    }
        }

        return val;
    }

    //Funzione che importa il file
    public void importFile() {

        try {

            mapGroupRigaOff = new Map<String, List<Z_RigaOfferta__c>>();

            //05/09/2017:ABorsani:aggiunta variabile mapGrpFields per CRM-793:Configurazione Import nuovo file da tipre con campi per nuovo pricing
            mapGrpFields = new Map<String, Z_Gruppo_offerta__c>();
            //

            mapProdCodeRigaOff = new Map<String, List<Z_RigaOfferta__c>>();
            mapCodTipreRigaOff = new Map<String, List<Z_RigaOfferta__c>>();
            mapProdCodeArtTest = new Map<String, List<Z_ArticoloTestaletto__c>>();
            mapGroupArtTest = new Map<String, List<Z_ArticoloTestaletto__c>>();

            setGroupName = new Set<String>();
            setProdCode = new Set<String>();
            setCodTipre = new Set<String>();

            //Create liste per ordine articoli del file
            List<String> listProdCode = new List<String>();
            List<String> listCodTipre = new List<String>();

            //Inizializzo la mappa mCampiRigaOfferta con etichetta campo (utilizzato nella configurazione) e campo fisico
            initMapCampiRigaOfferta();
            initMapCampArtTest();

            //Rimuovo i messaggi eventualmente presenti
            ApexPages.Message[] messages = ApexPages.getMessages();
            for (ApexPages.Message m : messages) {
                m = null;
            }

            if (document.Body == null) {
                SystemMessage.messageWarning('Selezionare un file prima di salvare.');
                return;
            }

            //Query su tutti i campi dell'offerta + i gruppi associati
            String queryOff = getAllfieldsQuery('Z_Offerta__c', false);

            //18/11/2015:ABorsani:aggiunto campo Z_ListinoGG__r.Name
            /*queryOff += ', (' + queryOffGr + ' from Gruppi_offerta__r), Z_Listino__r.Name, Z_ListinoGG__r.Name,' +
                    'Opportunity__r.Vendita_Diretta__c ' +
                    ' from Z_Offerta__c';
            queryOff += ' where id=\'' + idOff + '\'';
            System.debug('### queryOff: ' + queryOff);*/
            queryOff += ', Z_Listino__r.Name, Z_ListinoGG__r.Name, Opportunity__r.Vendita_Diretta__c from Z_Offerta__c';
            queryOff += ' where id=\'' + idOff + '\'';
            System.debug('### queryOff: ' + queryOff);
            List<Z_Offerta__c> voff = Database.query(queryOff);

            if (!voff.isEmpty()) {

                //Offerta in corso
                offertaCtrl = voff[0];

                String queryOffGr = getAllfieldsQuery('Z_Gruppo_offerta__c', false);
                queryOffGr += ' from Z_Gruppo_offerta__c where Z_Offerta__c =\'' + offertaCtrl.Id + '\'';
                System.debug('### queryOffGr: ' + queryOffGr);
                gruppoOfferta = Database.query(queryOffGr);

                //26/07/2012:ABorsani:controllo che il listino sia stato specificato
                if (offertaCtrl.Z_Listino__c == null) {
                    SystemMessage.messageError('E\' necessario indicare il listino all\'interno della scheda offerta.');return;
                }
            }

            //02/10/2012:ABorsani: gestione importazione campi sul gruppo dell'offerta
            //Map<Integer,String> mappaCampiSep = new Map<Integer,String>();
            Map<Integer, Z_Configuration_Fields_Details__c> mappaCampiSep = new Map<Integer, Z_Configuration_Fields_Details__c>();

            //Mappa usata nel caso di file con campi definiti dalla posizione
            //Indice: nome del campo
            ////List<Integer>: posizione e lunghezza
            //08/10/2018:ABorsani:dato che i campi possono avere la stessa etichetta, il tipo di mappa verrà aggiornato
            //Map<String,Z_Configuration_Fields_Details__c> mappaCampiPosizione = new Map<String,Z_Configuration_Fields_Details__c>();
            Map<String, List<Z_Configuration_Fields_Details__c>> mappaCampiPosizione = new Map<String, List<Z_Configuration_Fields_Details__c>>();
            //

            //righe offerta: si procede sempre con inserimento, mai aggiornamento o eliminazione
            List<Z_RigaOfferta__c> vRighe = new List<Z_RigaOfferta__c>();
            Integer righeHeaderDaIgnorare = Integer.valueOf(config.Z_Numero_di_righe_da_ignorare__c != null ? config.Z_Numero_di_righe_da_ignorare__c : 0);
            Integer righeFooterDaIgnorare = Integer.valueOf(config.Z_NumRighePediceIgnorare__c != null ? config.Z_NumRighePediceIgnorare__c : 0);

            List<Z_ArticoloTestaletto__c> listArtTest = new List<Z_ArticoloTestaletto__c>();

            //Costruisco le mappe
            if (config != null && !config.Configurations_Fields_Details__r.isEmpty()) {

                for (Z_Configuration_Fields_Details__c c : config.Configurations_Fields_Details__r) {
                    if (config.Z_Tipologia_separazione__c == 'Separatore') {

                        Integer num = 0;
                        try {
                            num = Integer.valueOf(c.Name);
                        } catch (Exception ex) {
                            SystemMessage.messageError('Numero campo non riconosciuto nella configurazione: ' + ex);return;
                        }

                        //mappaCampiSep.put(num,c.Z_Tipo_campo__c);
                        mappaCampiSep.put(num, c);

                    } else if (config.Z_Tipologia_separazione__c == 'Posizionale') {

                        //Associo il nome del campo al record di configurazione
                        //08/10/2018:ABorsani:sostituzione logica precedente qualora più campi hanno la stessa etichetta
                        //mappaCampiPosizione.put(c.Z_Tipo_campo__c, c);
                        String keyCampo = c.Z_Tipo_campo__c;

                        if (!mappaCampiPosizione.containsKey(keyCampo)) {
                            mappaCampiPosizione.put(keyCampo, new List<Z_Configuration_Fields_Details__c>{
                                    c
                            });
                        } else {
                            mappaCampiPosizione.get(keyCampo).add(c);
                        }
                        //
                    }
                }
            } //if(config!=null && config.Configurations_Fields_Details__r.isEmpty())
            System.debug('### mappaCampiSep: ' + mappaCampiSep);

            String grpNameAdded;

            //Mappa che contiene i gruppi in essere sull'offerta
            Map<String, Z_Gruppo_offerta__c> mapNameGrpOff = new Map<String, Z_Gruppo_offerta__c>();
            /*for(Z_Gruppo_offerta__c grpOff :offertaCtrl.Gruppi_offerta__r)*/
            for (Z_Gruppo_offerta__c grpOff : gruppoOfferta) {
                mapNameGrpOff.put(grpOff.Name, grpOff);
            }

            System.debug('### gruppi esistenti offerta: ' + mapNameGrpOff.keySet() + '\n### setGroupName ' + setGroupName + '\n###  ' + config);

            //03/10/2012:ABorsani: mappa che contiene informazioni per i gruppi
            Map<String, Z_Gruppo_offerta__c> mapGrpOffInfo = new Map<String, Z_Gruppo_offerta__c>();

            //Verifico se sia stato sempre indicato il nome del gruppo, altrimenti
            // considero il nome presente nella casella di testo oppure viene
            // indicato un nome di gruppo fittizio
            if (isGroupByGruppo && (setGroupName.contains('') || (config != null && !config.Z_Linea_inclusa_nel_file__c))) {

                if (setGroupName.contains('')) setGroupName.remove('');

                //Alcune righe non hanno il nome del gruppo valorizzato, pertanto leggo
                //il nome del gruppo rimanente sulla casella di testo
                System.debug('### newGrpOff:' + newGrpOff);

                if (isNewgroup) {

                    if (newGrpOff.Name != null) {
                        newGrpOff.Name = newGrpOff.Name.trim();
                    }

                    if (newGrpOff.Name == null || newGrpOff.Name == '') {
                        newGrpOff.Name.addError(Label.SpecifyValue);
                        return;
                    }

                    currentGroupSelected = newGrpOff.Name;
                } else {
                    newGrpOff.Name = currentGroupSelected;
                }

                //Verifico se il nome si riferisce a un gruppo esistente
                if (!mapNameGrpOff.isEmpty()) {

                    //Il gruppo non è incluso in quelli in essere né
                    // su quelli specificati nel file
                    if (/*!mapNameGrpOff.containsKey(newGrpOff.Name) &&*///MRicotta	BICSWT-1218
                            !setGroupName.contains(newGrpOff.Name)) {
                        //Il gruppo deve essere creato
                        setGroupName.add(newGrpOff.Name);
                    }
                    grpNameAdded = newGrpOff.Name;
                } else {

                    System.debug('### no gruppi trovati ' + setGroupName.contains(newGrpOff.Name));

                    if (!setGroupName.contains(newGrpOff.Name)) {
                        setGroupName.add(newGrpOff.Name);grpNameAdded = newGrpOff.Name;
                    }
                }

            } //if(setGroupName.contains('') || (config!=null && !config.Z_Linea_inclusa_nel_file__c))


            String tmpString;
            //system.debug('$$$ document '+document);

            List<String> riga;
            Integer index = 0;
            //integer totalRows = listRows.size();
            Boolean error = false;
            Boolean isFirst = true;

            Z_Configuration_Fields_Details__c tmpConfigField;
            String rigaOffObjName = SObjectType.Z_RigaOfferta__c.getName();
            String grpOffObjName = SObjectType.Z_Gruppo_offerta__c.getName();
            String artTestObjName = SObjectType.Z_ArticoloTestaletto__c.getName();
            //sObject sObjRigaOff;
            //sObject sObjGrpOff;
            //String nomeApiCampo;

            //Mappa utilizzata per il caricamento di prodotti variante da file
            Map<String, Set<String>> mapCodProdVersion = new Map<String, Set<String>>();

            Boolean skipRiga = false;
            List<Object> listObjValue = new List<Object>();

            Integer numMaxRighe = (config.Z_NumMaxRighe__c != null ? Integer.valueOf(config.Z_NumMaxRighe__c) : -1);

            String hexBody = EncodingUtil.convertToHex(document.Body);
            List<Integer> bodyHex = new List<Integer>();
            Integer size = hexBody.length();
            Integer tmpChar;
            Map<String, Integer> hexMap = StringUtilities.hexMap;

            Boolean isFileReadable = true;
            String[] listFileRow;

            //Verifico possibilità di lettura come UTF-8
            try {

                listFileRow = document.Body.toString().split('\n');

            } catch (Exception e) {
                isFileReadable = false;
            }

            System.debug('$$$ leggibile come UTF-8: ' + isFileReadable);

            if (config.Name == Cost.OFFERTA_SOFTWARE_TESTALETTO) {  //File testaletto


                if (isFileReadable) {
                    for (String fileRow : listFileRow) {

                        index++;

                        if (!Offerta_Testaletto.readRow(fileRow, index, righeHeaderDaIgnorare, numMaxRighe,
                                artTestObjName, config, tmpConfigField, mappaCampiSep, listObjValue, mapGrpOffInfo, grpNameAdded,
                                listArtTest, mapGroupArtTest, mappaCampiPosizione, mCampiArtTest, isGroupByGruppo, offertaCtrl, setGroupName,
                                mapProdCodeArtTest, setProdCode, listProdCode)) {
                            return;
                        }


                        if (numMaxRighe != -1 && index > numMaxRighe) {

                            SystemMessage.messageWarning('Elaborazione file limitata per raggiungimento numero massimo di righe presunte nel file: [' + numMaxRighe +
                                    ']. Verificare l\'effettiva importazione delle righe previste. In caso di necessita\' contattare l\'amministratore del sistema');
                            break;
                        }
                    }
                } else {

                    //File non leggibile com UTF-8

                    for (Integer i = 0; i < size; i += 2) {

                        tmpChar = (hexMap.get(hexBody.substring(i, i + 1)) * 16) +
                                (hexMap.get(hexBody.substring(i + 1, i + 2)));
                        bodyHex.add(tmpChar);

                        if (tmpChar == 10) {    //Trovato ritorno a capo - newline
                            index++;

                            if (!Offerta_Testaletto.readRow(String.fromCharArray(bodyHex), index, righeHeaderDaIgnorare, numMaxRighe,
                                    artTestObjName, config, tmpConfigField, mappaCampiSep, listObjValue, mapGrpOffInfo, grpNameAdded,
                                    listArtTest, mapGroupArtTest, mappaCampiPosizione, mCampiArtTest, isGroupByGruppo, offertaCtrl, setGroupName,
                                    mapProdCodeArtTest, setProdCode, listProdCode)) {
                                return;
                            }

                            bodyHex.clear();

                            if (numMaxRighe != -1 && index > numMaxRighe) {

                                SystemMessage.messageWarning('Elaborazione file limitata per raggiungimento numero massimo di righe presunte nel file: [' + numMaxRighe +
                                        ']. Verificare l\'effettiva importazione delle righe previste. In caso di necessita\' contattare l\'amministratore del sistema');
                                break;
                            }
                        }

                    } //for(Integer i=0;i<size;i+=2)

                    //Elaborazione riga rimanente
                    if (!bodyHex.isEmpty()) {

                        index++;

                        if (!Offerta_Testaletto.readRow(String.fromCharArray(bodyHex), index, righeHeaderDaIgnorare, numMaxRighe,
                                artTestObjName, config, tmpConfigField, mappaCampiSep, listObjValue, mapGrpOffInfo, grpNameAdded,
                                listArtTest, mapGroupArtTest, mappaCampiPosizione, mCampiArtTest, isGroupByGruppo, offertaCtrl, setGroupName,
                                mapProdCodeArtTest, setProdCode, listProdCode)) {
                            return;
                        }

                        bodyHex.clear();
                    }
                }

                /*
                for(Integer i=0;i<size;i+=2){

                    tmpChar = (hexmap.get(hexBody.substring(i,i+1))*16) +
                              (hexmap.get(hexBody.substring(i+1,i+2)));
                    bodyHex.add(tmpChar);

                    if(tmpChar==10){    //Trovato ritorno a capo - newline
                        index ++;

                        if(!Offerta_Testaletto.readRow(String.fromCharArray(bodyHex),index,righeHeaderDaIgnorare, numMaxRighe,
                                  artTestObjName,config, tmpConfigField, mappaCampiSep, listObjValue,  mapGrpOffInfo, grpNameAdded,
                                  listArtTest, mapGroupArtTest, mappaCampiPosizione, mCampiArtTest, isGroupByGruppo, offertaCtrl, setGroupName,
                                  mapProdCodeArtTest, setProdCode))
                            return;

                        bodyHex.clear();
                    }

                } //for(Integer i=0;i<size;i+=2)

                //Elaborazione riga rimanente
                if(!bodyHex.isEmpty()){

                    index ++;

                    if(!Offerta_Testaletto.readRow(String.fromCharArray(bodyHex),index,righeHeaderDaIgnorare, numMaxRighe,
                                  artTestObjName,config, tmpConfigField, mappaCampiSep, listObjValue, mapGrpOffInfo, grpNameAdded,
                                  listArtTest, mapGroupArtTest, mappaCampiPosizione, mCampiArtTest, isGroupByGruppo, offertaCtrl, setGroupName,
                                  mapProdCodeArtTest, setProdCode))
                            return;

                    bodyHex.clear();
                }
            */
            } else {      //FILE di articoli dell'offerta

                if (isFileReadable) {
                    for (String fileRow : listFileRow) {

                        index++;

                        if (readRow(fileRow, index, righeHeaderDaIgnorare, numMaxRighe,
                                rigaOffObjName, grpOffObjName, tmpConfigField, mappaCampiSep, mapCodProdVersion,
                                mapGrpOffInfo, listObjValue, grpNameAdded, vRighe, mappaCampiPosizione, listProdCode, listCodTipre) == null) {
                            return;
                        }

                        if (numMaxRighe != -1 && index > numMaxRighe) {

                            SystemMessage.messageWarning('Elaborazione file limitata per raggiungimento numero massimo di righe presunte nel file: [' + numMaxRighe +
                                    ']. Verificare l\'effettiva importazione delle righe previste. In caso di necessita\' contattare l\'amministratore del sistema');
                            break;
                        }

                    }

                } else {

                    //File non leggibile com UTF-8

                    for (Integer i = 0; i < size; i += 2) {

                        tmpChar = (hexMap.get(hexBody.substring(i, i + 1)) * 16) +
                                (hexMap.get(hexBody.substring(i + 1, i + 2)));
                        bodyHex.add(tmpChar);

                        if (tmpChar == 10) {    //Trovato ritorno a capo - newline
                            index++;

                            if (readRow(String.fromCharArray(bodyHex), index, righeHeaderDaIgnorare, numMaxRighe,
                                    rigaOffObjName, grpOffObjName, tmpConfigField, mappaCampiSep, mapCodProdVersion,
                                    mapGrpOffInfo, listObjValue, grpNameAdded, vRighe, mappaCampiPosizione, listProdCode, listCodTipre) == null) {
                                return;
                            }

                            bodyHex.clear();

                            if (numMaxRighe != -1 && index > numMaxRighe) {

                                SystemMessage.messageWarning('Elaborazione file limitata per raggiungimento numero massimo di righe presunte nel file: [' + numMaxRighe +
                                        ']. Verificare l\'effettiva importazione delle righe previste. In caso di necessita\' contattare l\'amministratore del sistema');
                                break;
                            }
                        } //if(tmpChar==10)
                    }

                    //Elaborazione riga rimanente
                    if (!bodyHex.isEmpty()) {

                        index++;

                        if (readRow(String.fromCharArray(bodyHex), index, righeHeaderDaIgnorare, numMaxRighe,
                                rigaOffObjName, grpOffObjName, tmpConfigField, mappaCampiSep, mapCodProdVersion,
                                mapGrpOffInfo, listObjValue, grpNameAdded, vRighe, mappaCampiPosizione, listProdCode, listCodTipre) == null) {
                            return;
                        }

                        bodyHex.clear();
                    }

                }
                /*
                for(Integer i=0;i<size;i+=2){

                    tmpChar = (hexmap.get(hexBody.substring(i,i+1))*16) +
                              (hexmap.get(hexBody.substring(i+1,i+2)));
                    bodyHex.add(tmpChar);

                    if(tmpChar==10){    //Trovato ritorno a capo - newline
                        index ++;

                        if(readRow(String.fromCharArray(bodyHex), index, righeHeaderDaIgnorare, numMaxRighe,
                            rigaOffObjName, grpOffObjName, tmpConfigField, mappaCampiSep, mapCodProdVersion,
                            mapGrpOffInfo, listObjValue,grpNameAdded, vRighe, mappaCampiPosizione)==null)
                            return;

                        bodyHex.clear();

                        if(numMaxRighe!=-1 && index > numMaxRighe){

                            SystemMessage.messageWarning('Elaborazione file limitata per raggiungimento numero massimo di righe presunte nel file: ['+numMaxRighe+
                                                        ']. Verificare l\'effettiva importazione delle righe previste. In caso di necessita\' contattare l\'amministratore del sistema');
                            break;
                        }
                    } //if(tmpChar==10)
                }

                //Elaborazione riga rimanente
                if(!bodyHex.isEmpty()){

                    index ++;

                    if(readRow(String.fromCharArray(bodyHex), index, righeHeaderDaIgnorare, numMaxRighe,
                        rigaOffObjName, grpOffObjName, tmpConfigField, mappaCampiSep, mapCodProdVersion,
                        mapGrpOffInfo, listObjValue,grpNameAdded, vRighe, mappaCampiPosizione)==null)
                        return;

                    bodyHex.clear();
                }
               */
            } //else di if(config.Name==Cost.OFFERTA_SISTEMA_TESTALETTO)

            //List<String> listRows = StringUtilities.getUTF8Body(document.Body).split('\n');
            //system.debug('$$$ listRows '+listRows);

            List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
            Z_Gruppo_offerta__c tmpGrp, grpDescr;

            if (isGroupByGruppo) { //RAGGRUPPAMENTO PER GRUPPO

                System.debug('### setGroupName ' + setGroupName);

                //Inserimento e recupero gruppi se non censiti sull'offerta
                for (String grpName : setGroupName) {
                    //if (!mapNameGrpOff.containsKey(grpName)) {//MRicotta	BICSWT-1218

                        //05/09/2017:ABorsani:aggiunta per CRM-793
                        tmpGrp = (mapGrpFields != null && mapGrpFields.containsKey(grpName)) ?
                                mapGrpFields.get(grpName) : new Z_Gruppo_offerta__c();
                        //

                        tmpGrp.Name = grpName;
                        tmpGrp.Z_Offerta__c = offertaCtrl.Id;
                        tmpGrp.Z_QuadroMontatoCablato__c = (offertaCtrl.Z_Tipo__c == OffertaTipoQuadri && isQMC);

                        System.debug('$$$ tmpGrp ' + tmpGrp);
                        System.debug('$$$ grpNameAdded ' + grpNameAdded);
                        System.debug('$$$ grpName ' + grpName);
                        System.debug('$$$ grpName ' + mapNameGrpOff);

                        //Caso in cui non è presente la linea all'interno del file
                        if (grpNameAdded != null && grpName == grpNameAdded && mapNameGrpOff.get(grpName)?.Id == null) {//MRicotta	BICSWT-1218 //MRicotta	BICSWT-1218
                            tmpGrp.Z_Descrizione__c = gruppoDescr.trim();
                        } else
                                if (!config.Z_DescrLineaInclusaFile__c) {
                                    tmpGrp.Z_Descrizione__c = tmpGrp.Name;
                                } else
                                        if (config.Z_DescrLineaInclusaFile__c) {

                                            //Mediante mappa avente come chiave il nome del gruppo, recupero la descrizione

                                            //03/10/2012:ABorsani:gestione campi per informazioni gruppo
                                            if (mapGrpOffInfo.containsKey(grpName)) {
                                                grpDescr = mapGrpOffInfo.get(grpName);tmpGrp.Z_Descrizione__c = grpDescr.Z_Descrizione__c != null ? grpDescr.Z_Descrizione__c : grpName;
                                            }

                                        } //if(config.Z_DescrLineaInclusaFile__c)

                        if (mapNameGrpOff.containsKey(grpName)) tmpGrp.Id = mapNameGrpOff.get(grpName).Id;
                        listGrp.add(tmpGrp);
                        mapNameGrpOff.put(grpName, tmpGrp);
                    //}
                } //if(!mapNameGrpOff.containsKey(grpName))
            } //if(isGroupByGruppo)

            Savepoint sp;

            try {

                if (!listGrp.isEmpty()) {
                    sp = Database.setSavepoint();
                    upsert listGrp;

                    loadPickListGruppi();
                }

                //Valorizzazione Id gruppo sulle righe dell'offerta
                Z_Gruppo_offerta__c tmpGrpOff, grpArtTest;
                for (String grpName : mapNameGrpOff.keySet()) {

                    //system.debug('### mapGroupRigaOff '+mapGroupRigaOff+' - grpName '+grpName);

                    if (mapGroupRigaOff.containsKey(grpName)) {

                        tmpGrpOff = mapNameGrpOff.get(grpName);

                        //system.debug('### tmpGrpOff '+tmpGrpOff+' - grpName '+grpName);

                        for (Z_RigaOfferta__c rigaOff : mapGroupRigaOff.get(grpName)) {
                            rigaOff.Z_GruppOfferta__c = tmpGrpOff.Id;
                        }

                        mapGroupRigaOff.remove(grpName);
                    } else
                            if (mapGroupArtTest.containsKey(grpName)) {

                                grpArtTest = mapNameGrpOff.get(grpName);
                                mapGroupArtTest.remove(grpName);
                                break;
                            } //else di if(mapGroupRigaOff.containsKey(grpName))
                } //for(String grpName :

                //Recupero i prodotti
                Map<String, Product2> mapProd = new Map<String, Product2>();
                Map<String, Product2> mapProdTipre = new Map<String, Product2>();

                System.debug('### setProdCode ' + setProdCode + '\nlistProdCode ' + listProdCode);

                //Set prodotti mancanti in anagrafica
                Set<String> setProdCodeMissing = new Set<String>();

                Boolean isVariante;
                Boolean isEsic;

                //I prezzi dei prodotti "standard" sono da ricercare all'interno del listino selezionato
                //15/11/2013:ABorsani: aggiunto campo Z_eSic__c
                // 13/10/2015 -RB: Aggiunti campi Costo PDB e Costo PDB Group
                for (Product2 prod : [
                        SELECT Id,ProductCode, Z_Squadra__c, Z_Squadra__r.Name,
                                Z_Squadra__r.ProductCode, Z_Costo_produzione__c, Z_CostoUnitario__c,
                                RecordTypeId, Family, Z_NON_BT_LG__c,Z_Cod_Prod_Tipre__c, Z_eSic__c,
                                Z_CostoPDB__c, Z_Costo_PDB_Group__c, (
                                SELECT Id, UnitPrice,Pricebook2Id, Pricebook2.Name
                                FROM PricebookEntries
                                WHERE Pricebook2Id IN :listListini
                                AND IsActive = TRUE
                        ),//conterrà il listino di riferimento e quello fornitori
                        (
                                SELECT Z_PrezzoVariabile__c, Z_Listino__c, Z_Listino__r.Name
                                FROM Estensioni_prezzi_prodotti__r
                                WHERE Z_Listino__c IN :listEstList
                        )//conterrà il listino di riferimento e quello fornitori
                        FROM Product2
                        WHERE (ProductCode IN :setProdCode
                        OR Z_Cod_Prod_Tipre__c IN :setCodTipre)
                        AND
                        RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                        AND IsActive = TRUE
                ]) {

                    mapProd.put(prod.ProductCode, prod);

                    if (prod.Z_NON_BT_LG__c) {

                        System.debug('$$$ mapCodTipreRigaOff.keySet() ' + mapCodTipreRigaOff.keySet() + '\nprod.Z_Cod_Prod_Tipre__c ' + prod.Z_Cod_Prod_Tipre__c);

                        if (mapCodTipreRigaOff.containsKey(prod.Z_Cod_Prod_Tipre__c)) { //Verifico l'esistenza di eventuali righe caricate con codice Tipre

                            if (!mapProdCodeRigaOff.containsKey(prod.ProductCode))
                            //Sposto le righe dei prodotti tipre sulla mappa delle righe dei prodotti BT
                            {
                                mapProdCodeRigaOff.put(prod.ProductCode, mapCodTipreRigaOff.remove(prod.Z_Cod_Prod_Tipre__c));
                            } else
                            //(caso rarissimo) ho caricato lo stesso articolo NON BT
                            // - con il codice BT
                            // - con quello Tipre
                            {
                                mapProdCodeRigaOff.get(prod.ProductCode).addAll(mapCodTipreRigaOff.remove(prod.Z_Cod_Prod_Tipre__c));
                            }

                            if (!setProdCode.contains(prod.ProductCode)) {
                                System.debug('$$$ listProdCode ' + listProdCode);
                                listProdCode.add(prod.ProductCode);
                                setProdCode.add(prod.ProductCode);
                            }
                        }

                        setCodTipre.remove(prod.Z_Cod_Prod_Tipre__c);
                    }//if(prod.Z_NON_BT_LG__c)
                }
                //system.debug('$$$ config.Z_CreaNuovoProdotto__c '+config.Z_CreaNuovoProdotto__c);


                //16/10/2013:sanastasi: recupero il prodotto fittizio specificato nella configurazione
                //15/11/2013:ABorsani: aggiunto campo Z_eSic__c
                // 13/10/2015 -RB: Aggiunti campi Costo PDB e Costo PDB Group
                List<Product2> listOfGenericProducts = new List<Product2>([
                        SELECT Id,ProductCode, Z_Squadra__c, Z_Squadra__r.Name,
                                Z_Squadra__r.ProductCode, Z_Costo_produzione__c, Z_CostoUnitario__c,
                                RecordTypeId, Family, Z_NON_BT_LG__c,Z_Cod_Prod_Tipre__c, Z_eSic__c,
                                Z_CostoPDB__c, Z_Costo_PDB_Group__c, (
                                SELECT Id, UnitPrice,Pricebook2Id, Pricebook2.Name
                                FROM PricebookEntries
                                WHERE Pricebook2Id IN :listListini
                        ),//conterrà il listino di riferimento e quello fornitori
                        (
                                SELECT Z_PrezzoVariabile__c, Z_Listino__c, Z_Listino__r.Name
                                FROM Estensioni_prezzi_prodotti__r
                                WHERE Z_Listino__c IN :listEstList
                        )//conterrà il listino di riferimento e quello fornitori
                        FROM Product2
                        WHERE Id = :config.Z_Nome_Prodotto_Generico__c
                ]);
                Boolean isGenericProduct = false;
                Product2 genericProduct;
                if (!listOfGenericProducts.isEmpty()) {
                    genericProduct = listOfGenericProducts[0];
                }  //prodotto fittizio

                System.debug('$$$ - Generic Product: ' + genericProduct);

                //17/10/2013:sanastasi:articoli TiPre NON in anagrafica (gestione dei prodotti "vbarra")
                if (genericProduct != null && config.Z_CreaNuovoProdotto__c == true) {
                    //isGenericProduct = true;
                    for (String pcode : setCodTipre) {
                        System.debug('$$$ - Tipre Product Code: ' + pcode);
                        if (!setProdCode.contains(pcode)) {
                            listProdCode.add(pcode);
                            setProdCode.add(pcode);
                            //Sposto le righe dei prodotti tipre sulla mappa delle righe dei prodotti BT
                            if (!mapProdCodeRigaOff.containsKey(pcode)) {
                                mapProdCodeRigaOff.put(pcode, mapCodTipreRigaOff.remove(pcode));
                            } else {
                                mapProdCodeRigaOff.get(pcode).addAll(mapCodTipreRigaOff.remove(pcode));
                            }
                            setCodTipre.remove(pcode);
                        }
                    }
                }

                Map<String, String> mapVarianteProdOrig = new Map<String, String>();

                //Set usato per segnalare errori in caso di varianti esistenti
                Set<String> setVariantiCreated = new Set<String>();

                //14/01/2013:ABorsani: creazione prodotti di tipo variante
                if (config.Z_CreaNuovoProdotto__c) {
                    mapVarianteProdOrig = creaProdottiVarianti(mapCodProdVersion, setProdCodeMissing, mapProd, setVariantiCreated);
                }

                if (!listArtTest.isEmpty()) { //Inserimento articoli testaletto

                    //Generazione articoli testaletto
                    Product2 tmpProd;
                    Map<String, String> mapCodProdSquadra = new Map<String, String>();
                    Map<String, Z_Gruppo_offerta__c> mapSquadraGruppo = new Map<String, Z_Gruppo_offerta__c>();
                    String squadraName;

                    //Recupero il prodotto testaletto
                    if (String.isEmpty(prodCS.Z_ProdCodeTestaletto__c)) {
                        SystemMessage.messageError('Non è stato specificato il codice del prodotto testaletto. Contattare l\'amministratore del sistema.');

                        stopImport(sp);
                        return;
                    }

                    //Cerco il prodotto testaletto
                    List<Product2> listPrdTest = [
                            SELECT Id,Name,ProductCode, Z_Squadra__r.ProductCode,Z_Squadra__r.Name
                            FROM Product2
                            WHERE ProductCode = :prodCS.Z_ProdCodeTestaletto__c
                    ];
                    if (listPrdTest.isEmpty()) {
                        SystemMessage.messageError('Non è stato trovato il prodotto testaletto. Contattare l\'amministratore del sistema.');

                        stopImport(sp);
                        return;
                    }

                    //Verifico se l'articolo testaletto della riga offerta dovrà essere raggruppato per squadra
                    checkSquadraProdotto(tmpProd, mapNameGrpOff, mapSquadraGruppo, mapCodProdSquadra, false, null);

                    //Scorro la mappa <codice prodotto riga offerta>,<lista righe offerta da inserire>
                    //for(String prodCode: mapProdCodeArtTest.keyset())
                    for (String prodCode : listProdCode) {

                        if (mapProd.containsKey(prodCode)) {

                            tmpProd = mapProd.get(prodCode);

                            //15/11/2013:ABorsani: creato metodo per determinare la variante
                            //isVariante = (tmpProd.Family == prodCs.TipoProdVariante__c);
                            //isVariante = isProdVariante(tmpProd);
                            isVariante = false;

                            List<Integer> listPos = new List<Integer>();
                            Set<Integer> setPos = new Set<Integer>();

                            Integer i = 0;
                            Boolean isFirstProdMissing = true;
                            String msgProdMissing;

                            System.debug('$$$ mapProdCodeArtTest.size() ' + mapProdCodeArtTest.size());

                            //Scorro gli articoli testaletto associati al codice prodotto
                            for (Z_ArticoloTestaletto__c artTest : mapProdCodeArtTest.get(prodCode)) {

                                artTest.Z_Prodotto__c = tmpProd.Id;
                                //artTest.Z_Costo__c    = tmpProd.Z_Costo_produzione__c;

                                //if(!tmpProd.PricebookEntries.isEmpty())
                                setPrezzoListinoFisso(artTest, tmpProd, tmpProd.PricebookEntries, isVariante, tmpProd, 1);

                            } //for(Z_ArticoloTestaletto__c artTest:

                            setProdCode.remove(prodCode);

                        } //if(mapProd.containsKey(prodCode))
                        else {

                            //Codice Prodotto NON esistente in anagrafica
                            setProdCodeMissing.add(prodCode);
                            System.debug('### Prodotto inesistente: ' + prodCode);

                        } //else di if(mapProd.containsKey(prodCode))

                        mapProdCodeArtTest.remove(prodCode);

                    } //for(String prodCode:


                    if (!setProdCodeMissing.isEmpty()) {

                        //Rimozione righe non trovate
                        List<Integer> listPos = new List<Integer>();
                        Integer i = 0;
                        for (Z_ArticoloTestaletto__c artTest : listArtTest) {

                            if (artTest.Z_Prodotto__c == null) {
                                if (!listPos.isEmpty()) {
                                    listPos.add(0, i);
                                } else {
                                    listPos.add(i);
                                }
                            }

                            i++;
                        }

                        for (Integer pos : listPos) {
                            listArtTest.remove(pos);
                        }

                        checkMissingArtTestaletto(setProdCodeMissing);
                    }

                    if (!listArtTest.isEmpty()) {
                        Z_RigaOfferta__c rigaOff = new Z_RigaOfferta__c(Z_Prodotto__c = listPrdTest[0].Id, Z_Descrizione__c = listPrdTest[0].Name, Z_Offerta__c = offertaCtrl.Id);
                        if (isGroupByGruppo) {
                            rigaOff.Z_GruppOfferta__c = grpArtTest.Id;
                        }

                        rigaOff.CreatedFromFile__c = true; //MRicotta BICSWT-1218

                        mapProdCodeRigaOff.put(listPrdTest[0].ProductCode, new List<Z_RigaOfferta__c>{
                                rigaOff
                        });

                        //RAGGRUPPAMENTO PER SQUADRA
                        raggruppaSquadreRigheOfferta(sp, mapNameGrpOff, mapSquadraGruppo, mapCodProdSquadra);

                        //Z_RigaOfferta__c rigaOff = new Z_RigaOfferta__c(Z_Prodotto__c=listPrdTest[0].Id, Z_Descrizione__c=listPrdTest[0].Name,
                        //                                              Z_Offerta__c= offertaCtrl.Id, Z_GruppOfferta__c=grpArtTest.Id);

                        rigaOff.CreatedFromFile__c = true; //MRicotta BICSWT-1218
                        insert rigaOff;

                        //Lego gli articoli testaletto alla riga attuale
                        for (Z_ArticoloTestaletto__c artTest : listArtTest) {
                            artTest.Z_RigaOfferta__c = rigaOff.Id;
                        }

                        //Inserimento articoli testaletto
                        insert listArtTest;

                        mapProd.clear();
                        listArtTest.clear();
                    } else {
                        error = true;
                    }

                } else
                //16/10/2013:sanastasi: commentato per gestire il caso "vbarra" (BT-V/QUADRI)
                //if(!mapProd.isEmpty()){   //Inserimento solo righe offerta
                {
                    //Scorrimento righe per valorizzazione dati prodotto
                    Product2 tmpProd;

                    vRighe.clear();

                    String squadraName;

                    Map<String, String> mapCodProdSquadra = new Map<String, String>();
                    Map<String, Z_Gruppo_offerta__c> mapSquadraGruppo = new Map<String, Z_Gruppo_offerta__c>();

                    //Scorro la mappa <codice prodotto riga offerta>,<lista righe offerta da inserire>
                    //for(String prodCode: mapProdCodeRigaOff.keyset()){

                    System.debug('$$$ - listProdCode: ' + listProdCode);

                    Integer prodCount = 0;
                    List<Integer> listProdCodeNotValid = new List<Integer>();
                    /*
                        //16/10/2013:sanastasi: recupero il prodotto fittizio specificato nella configurazione
                        List<Product2> listOfGenericProducts = new List<Product2>([
                            Select id,ProductCode, Z_Squadra__c, Z_Squadra__r.Name,
                                Z_Squadra__r.ProductCode, Z_Costo_produzione__c, Z_CostoUnitario__c,
                                RecordTypeId, Family, Z_NON_BT_LG__c,Z_Cod_Prod_Tipre__c,
                                (Select Id, UnitPrice,Pricebook2Id, Pricebook2.Name
                                    From PricebookEntries
                                    where Pricebook2Id in :listListini),//conterrà il listino di riferimento e quello fornitori
                                (Select Z_PrezzoVariabile__c, Z_Listino__c, Z_Listino__r.Name
                                    From Estensioni_prezzi_prodotti__r
                                    where Z_Listino__c in :listEstList)//conterrà il listino di riferimento e quello fornitori
                            From Product2
                            Where Id = :config.Z_Nome_Prodotto_Generico__c
                        ]);
                        boolean isGenericProduct = false;
                        Product2 genericProduct;
                        if (!listOfGenericProducts.isEmpty())
                            genericProduct = listOfGenericProducts[0];  //prodotto fittizio

                        system.debug('$$$ - Generic Product: ' + genericProduct);
                        */
                    for (String prodCode : listProdCode) {
                        System.debug('$$$ - prodCode: ' + prodCode + '\n\t$$$ - mapProdCodeRigaOff: ' + mapProdCodeRigaOff);

                        //16/10/2013:sanastasi: modificato per gestire il caso "vbarra" (BT-V/QUADRI)
                        if (mapProd.containsKey(prodCode)) {
                            //Codice prodotto presente in anagrafica
                            tmpProd = mapProd.get(prodCode);
                            isGenericProduct = false;
                            System.debug('$$$ - Prodotto in anagrafica: ' + tmpProd);
                        } else if (genericProduct != null && config.Z_CreaNuovoProdotto__c == true) {
                            //Codice prodotto NON presente in anagrafica ma opzione "Crea Prodotti Non Censiti" abilitata in configurazione
                            tmpProd = genericProduct;
                            isGenericProduct = true;
                            System.debug('$$$ - Prodotto NON in anagrafica con opzione abilitata: ' + tmpProd);
                        } else {
                            //Codice Prodotto NON esistente in anagrafica
                            setProdCodeMissing.add(prodCode);
                            if (!listProdCodeNotValid.isEmpty()) {
                                listProdCodeNotValid.add(0, prodCount);
                            } else {
                                listProdCodeNotValid.add(prodCount);
                            }
                            System.debug('$$$ -  Prodotto NON in anagrafica: ' + prodCode);
                            isGenericProduct = false;

                            //08/09/2016:ABorsani:aggiunto incremento contatore
                            prodCount++;
                            continue;
                        }
                        //sanastasi --- end

                        //15/11/2013:ABorsani: creato metodo per determinare la variante
                        //isVariante = (tmpProd.Family == prodCs.TipoProdVariante__c);
                        isVariante = isProdVariante(tmpProd);

                        //15/11/2013:Aborsani: aggiunto criterio variante
                        isEsic = isProdEsic(tmpProd);
                        //system.debug('### tmpProd '+tmpProd);

                        //Verifico se il raggruppamento dovrà essere per squadra
                        checkSquadraProdotto(tmpProd, mapNameGrpOff, mapSquadraGruppo, mapCodProdSquadra, isGenericProduct, prodCode);

                        List<Z_RigaOfferta__c> listRigaOff = mapProdCodeRigaOff.get(prodCode);
                        List<Integer> listPos = new List<Integer>();
                        Set<Integer> setPos = new Set<Integer>();

                        Integer i = 0;
                        Boolean isFirstProdMissing = true;
                        String msgProdMissing;

                        //system.debug('$$$ mapProdCodeRigaOff.get(prodCode) '+mapProdCodeRigaOff.get(prodCode));

                        System.debug('$$$ mapProdCodeRigaOff.size() ' + mapProdCodeRigaOff.size());
                        System.debug('$$$ mapProdCodeRigaOff.containsKey(prodCode) ' + mapProdCodeRigaOff.containsKey(prodCode)
                                + ' - prodCode ' + prodCode);

                        if (mapProdCodeRigaOff.containsKey(prodCode))
                        //Scorro le righe dell'offerta associate al prodotto
                        {
                            for (Z_RigaOfferta__c rigaOff : mapProdCodeRigaOff.get(prodCode)) {

                                // associazione riga offerta al prodotto
                                rigaOff.Z_Prodotto__c = tmpProd.Id;

                                //16/10/2013:sanastasi: se il prodotto è fittizio la descrizione della riga offerta
                                if (isGenericProduct == true) {
                                    rigaOff.Z_Descrizione__c = tmpProd.ProductCode + '_' + prodCode;
                                }

                                //15/11/2013:ABorsani: la variazione viene ignorata qualora il prodotto è un articolo gestita da eSic
                                //                      perché i prezzi di eSic sono quelli corretti
                                Decimal variazione = (rigaOff.Z_VariantePerc__c != null && rigaOff.Z_VariantePerc__c != 0 && !isEsic) ? rigaOff.Z_VariantePerc__c : 1;

                                //15/11/2013:ABorsani: imposto il valore corretto, per segnalare che la variazione è stata ignorata per gli articoli eSic
                                if (isEsic) {
                                    rigaOff.Z_VariantePerc__c = 1;
                                }

                                System.debug('$$$ - rigaOff: ' + rigaOff + '\n$$$ - tmpProd: ' + tmpProd + '\n$$$ - tmpProd.PricebookEntries: ' + tmpProd.PricebookEntries + '\n$$$ - isVariante: ' + isVariante + '\n$$$ - variazione: ' + variazione);

                                //if(!tmpProd.PricebookEntries.isEmpty())
                                if (!isVariante) {
                                    System.debug('$$$ - is not Variante');
                                    setPrezzoListinoFisso(rigaOff, tmpProd, tmpProd.PricebookEntries, isVariante, tmpProd, variazione);
                                } else {
                                    System.debug('$$$ - is Variante');
                                    //Non ci sono prezzi per la variante: recupero quelli del prodotto di origine
                                    //if(isVariante)

                                    //Recupero il codice del prodotto di origine della variante definito nel file
                                    String codProdOrig = mapVarianteProdOrig.get(prodCode);
                                    System.debug('$$$ prodCode ' + prodCode + '\ncodProdOrig ' + codProdOrig + '\nmapVarianteProdOrig.get(prodCode)' + mapVarianteProdOrig.get(prodCode));
                                    System.debug('$$$ mapProd.keySet() ' + mapProd.keySet());
                                    if (mapProd.containsKey(codProdOrig)) {

                                        Product2 prdOrig = mapProd.get(codProdOrig);
                                        System.debug('$$$ variazione ' + variazione + '\nprdOrig.PricebookEntries ' + prdOrig.PricebookEntries);

                                        setPrezzoListinoFisso(rigaOff, tmpProd, prdOrig.PricebookEntries, isVariante, prdOrig, variazione);

                                    } //if(mapProd.containsKey(codProdOrig))
                                } //if(isVariante)

                                //20/11/2012:ABorsani: controllo esistenza prezzo listino
                                if (rigaOff.Z_PrezzoListinoFisso__c == null) {
                                    rigaOff.Z_NoPrezzoListino__c = true;
                                }

                                //12/02/2013:ABorsani: controllo esistenza prezzo listino GG
                                if (!offertaCtrl.Opportunity__r.Vendita_Diretta__c && rigaOff.Z_ListinoGG_Fisso__c == null) {
                                    rigaOff.Z_NoPrezzoListinoGG__c = true;
                                }

                                //if(!tmpProd.Estensioni_prezzi_prodotti__r.isEmpty())
                                if (!isVariante) {
                                    setPrezzoListinoVariabile(rigaOff, tmpProd, tmpProd.Estensioni_prezzi_prodotti__r, isVariante, tmpProd, 1);
                                } else {

                                    //Non ci sono prezzi per la variante: recupero quelli del prodotto di origine
                                    //if(isVariante)

                                    //Recupero il codice del prodotto di origine della variante definito nel file
                                    String codProdOrig = mapVarianteProdOrig.get(prodCode);
                                    if (mapProd.containsKey(codProdOrig)) {

                                        Product2 prdOrig = mapProd.get(codProdOrig);
                                        //Decimal variazione = (rigaOff.Z_VariantePerc__c!=null?rigaOff.Z_VariantePerc__c:0);
                                        System.debug('$$$ variazione ' + variazione);

                                        setPrezzoListinoVariabile(rigaOff, tmpProd, prdOrig.Estensioni_prezzi_prodotti__r, isVariante, prdOrig, variazione);
                                    }
                                    //} //if(isVariante)
                                }

                                // 13/10/2015 -RB: Valorizzazione Costo PDB e Costo PDB Group
                                rigaOff.Z_Costo_PDB__c = tmpProd.Z_CostoPDB__c;
                                rigaOff.Z_Costo_PDB_Group__c = tmpProd.Z_Costo_PDB_Group__c;
                                // end

                                System.debug('### rigaOff ' + rigaOff);

                                i++;

                            }
                        } //for(Z_RigaOfferta__c rigaOff: mapProdCodeRigaOff.get(prodCode))

                        //19/04/2013:ABorsani: attendo a rimuovere il prodotto in quanto può essere l'origine di qualche variante
                        //mapProd.remove(prodCode);
                        setProdCode.remove(prodCode);
                        /* sanastasi
                            } //if(mapProd.containsKey(prodCode))

                            else{

                                //Codice Prodotto NON esistente in anagrafica
                                setProdCodeMissing.add(prodCode);
                                system.debug('### Prodotto inesistente: '+prodCode);

                                if(!listProdCodeNotValid.isEmpty())
                                    listProdCodeNotValid.add(0,prodCount);
                                else
                                    listProdCodeNotValid.add(prodCount);

                            } //else di if(mapProd.containsKey(prodCode))
                            */
                        prodCount++;

                    } //for(String prodCode: listProdCode)

                    //system.debug('$$$ listProdCodeNotValid '+listProdCodeNotValid);
                    //RIMOZIONE CODICI PRODOTTO NON VALIDI DALLA LISTA
                    if (!listProdCodeNotValid.isEmpty()) {

                        for (Integer pos : listProdCodeNotValid) {
                            listProdCode.remove(pos);
                        }

                        listProdCodeNotValid.clear();
                    }

                    //RAGGRUPPAMENTO PER SQUADRA
                    raggruppaSquadreRigheOfferta(sp, mapNameGrpOff, mapSquadraGruppo, mapCodProdSquadra);

                    //14/01/2013:ABorsani: rimozione righe offerta NON valide per prodotti non esistenti
                    RimuoviRigheNonValide(setProdCodeMissing, mapCodProdVersion);

                    //17/10/2013:sanastasi:segnalo codici tipre non validi solo se non e' presente il prodotto fittizio e l'opzione "Crea Prodotti Non Censiti" non e' abilitata in configurazione
                    if (!isGenericProduct) {
                        //11/07/2013:ABorsani:segnalo codici tipre non validi
                        checkMissingCodTipre();
                    }

                    for (String prodCode : listProdCode)
                    //for(List<Z_RigaOfferta__c> listRigaOff: mapProdCodeRigaOff.values())
                    //  vRighe.addAll(listRigaOff);
                    {
                        if (mapProdCodeRigaOff.containsKey(prodCode)) {
                            vRighe.addAll(mapProdCodeRigaOff.get(prodCode));
                        }
                    }


                    System.debug('### setProdCode.isEmpty() ' + setProdCode);

                    //if(setProdCode.isEmpty()){

                    System.debug('### vRighe:' + vRighe);

                    if (!vRighe.isEmpty()) {
                        //MRicotta	BICSWT-1218
                        for (Z_RigaOfferta__c rigaOff : vRighe) {
                            if (rigaOff.Z_MargineMedioGG__c != null || rigaOff.Z_Sconto__c != null) {
                                rigaOff.CreatedFromFile__c = false;
                            }
                        }
                        insert vRighe;

                        //05/09/2017:ABorsani:aggiunto ricalcolo per
                        //                      CRM-793 Configurazione Import nuovo file da tipre con campi per nuovo pricing

                        //Rilevamento presenza sconto e margine medio gg nelle righe, per
                        //1) evitare la sovrascrittura "margine medio gg" dall'aggiornamento del campo 04YD0000000PUFo
                        //2) calcolare il prezzo di vendita in base allo sconto

                        Map<Id, Z_RigaOfferta__c> mapROffUpd = new Map<Id, Z_RigaOfferta__c>();

                        Z_RigaOfferta__c tmpROff;
                        Map<Id, Z_RigaOfferta__c> mapRigaMargMedGG = new Map<Id, Z_RigaOfferta__c>();
                        Map<Id, Z_RigaOfferta__c> mapRigaSconto = new Map<Id, Z_RigaOfferta__c>();

                        for (Z_RigaOfferta__c rigaOff : vRighe) {

                            if (rigaOff.Z_MargineMedioGG__c != null) {
                                mapRigaMargMedGG.put(rigaOff.Id, rigaOff);
                            }

                            if (rigaOff.Z_Sconto__c != null) {
                                mapRigaSconto.put(rigaOff.Id, rigaOff);
                            }

                        } //for(Z_RigaOfferta__c rOff: vRighe)

                        //Estrazione righe offerta aventi sconto per ricalcolo prezzo di vendita
                        if (!mapRigaSconto.isEmpty()) {
                            for (Z_RigaOfferta__c rigaOff : [
                                    SELECT Id, Z_PrezzoListino__c
                                    FROM Z_RigaOfferta__c
                                    WHERE Id IN :mapRigaSconto.keySet()
                            ]) {

                                Offerta_Utils.calcolaPrezzoVendita(rigaOff, mapRigaSconto.get(rigaOff.Id).Z_Sconto__c);
                                rigaOff.CreatedFromFile__c = true;//MRicotta	BICSWT-1218
                                mapROffUpd.put(rigaOff.Id, rigaOff);
                            }
                        }

                        //Scorrimento mappa margine medio gg da applicare in aggiornamento
                        for (Z_RigaOfferta__c rigaOff : mapRigaMargMedGG.values()) {
                            rigaOff.CreatedFromFile__c = true;//MRicotta	BICSWT-1218
                            if (!mapROffUpd.containsKey(rigaOff.Id))
                            //Riapplico solo il margine medio gg
                            {
                                mapROffUpd.put(rigaOff.Id, rigaOff);
                            } else {
                                mapROffUpd.get(rigaOff.Id).Z_MargineMedioGG__c = rigaOff.Z_MargineMedioGG__c;
                            }
                        }

                        update mapROffUpd.values();

                        List<Sistema_Origine_Labels__mdt> solList = [SELECT OrigineImportaFile__c FROM Sistema_Origine_Labels__mdt WHERE DeveloperName = 'OriginiValues'];
                        offertaCtrl.Sistema_Origine__c = solList[0].OrigineImportaFile__c;
                        update offertaCtrl;
                        //

                    } else {
                        error = true;

                        stopImport(sp);
                    }

                    document.Body = null;

                } //if(!mapProd.isEmpty())
                /*
                    else{

                        stopImport(sp);

                        if(!setProdCode.isEmpty())
                            if(setVariantiCreated.isEmpty())
                                SystemMessage.messageError('Nessuno dei prodotti all\'interno del file risulta censito: '+retrieveMissingProduct());
                            else
                                for(String variante: setVariantiCreated)
                                    SystemMessage.messageError('La variante ['+variante+'] risulta legata al almeno un prodotto non valido');
                        else
                            SystemMessage.messageError('Non e\' stato specificato alcun prodotto: '+retrieveMissingProduct());

                        //11/07/2013:ABorsani:segnalo codici tipre non validi
                        checkMissingCodTipre();

                        return;
                    }
                    */
            } catch (Exception e) {

                stopImport(sp);

                System.debug('Exception ' + e.getmessage() + ' ' + e.getStackTraceString());

                SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
                error = true;
            }

            if (!error) {

                SystemMessage.messageConfirm('Import avvenuto con successo.');
                gruppoDescr = null;
                newGrpOff.Name = null;
                isQMC = false;
                addMessageUpdateRow();
            } else {
                SystemMessage.messageWarning('Non sono state trovate righe valide per l\'importazione: ' +
                        'modificare il contenuto del file secondo i messaggi precedenti.');
            }

            return;

        } catch (Exception e) {

            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
            return;
        }
    }

    //MRicotta	BICSWT-1218
    void addMessageUpdateRow(){
        List<Z_RigaOfferta__c> listRow = [SELECT Id, Name, Z_CodiceProdotto__c FROM Z_RigaOfferta__c WHERE RigaAggiornata__c = TRUE AND Z_Offerta__c = :offertaCtrl.Id];
        String righeAggiornate = '';
        for(Z_RigaOfferta__c riga : listRow){
            riga.RigaAggiornata__c = false;
            righeAggiornate += '\n ' + riga.Name + ' - ' + riga.Z_CodiceProdotto__c + ';';
        }
        if(righeAggiornate != ''){
            righeAggiornate = righeAggiornate.removeEnd(';');
            SystemMessage.messageConfirm(Label.RighePrevAggiornate + righeAggiornate );
            update listRow;
        }
    }

    void stopImport(Savepoint sp) {

        if (sp != null) {
            Database.rollback(sp);
        }
    }

    //15/11/2013:ABorsani: verifica se l'articolo sia una variante
    Boolean isProdVariante(Product2 tmpProd) {

        return tmpProd.Family == prodCS.TipoProdVariante__c;
    }

    //15/11/2013:ABorsani: qualora l'articolo sia gestito da eSic (flag apposito), la variazione
    //          percentuale NON deve essere considerata perché i prezzi di eSic sono quelli corretti
    Boolean isProdEsic(Product2 tmpProd) {

        return tmpProd.Z_eSic__c;
    }

    //Metodo utilizzato per determinare le squadre dei prodotti sulle righe offerta
    void checkSquadraProdotto(Product2 tmpProd,
            Map<String, Z_Gruppo_offerta__c> mapNameGrpOff,
            Map<String, Z_Gruppo_offerta__c> mapSquadraGruppo,
            Map<String, String> mapCodProdSquadra, Boolean isGenericProduct, String prodCode) {

        if (!isGroupByGruppo) {

            String squadraName = tmpProd.Z_Squadra__r.ProductCode;
            System.debug('### mapNameGrpOff.keySet() ' + mapNameGrpOff.keySet() +
                    ' - mapSquadraGruppo.keySet() ' + mapSquadraGruppo.keySet() +
                    ' - squadraName ' + squadraName);

            //Controllo che la squadra NON sia già censita e che sia una squadra nuova
            if (!mapNameGrpOff.containsKey(squadraName) && !mapSquadraGruppo.containsKey(squadraName)) {
                mapSquadraGruppo.put(squadraName, new Z_Gruppo_offerta__c(Name = tmpProd.Z_Squadra__r.ProductCode, Z_Descrizione__c = tmpProd.Z_Squadra__r.Name, Z_Offerta__c = offertaCtrl.Id));
            }
            if (!isGenericProduct) {
                mapCodProdSquadra.put(tmpProd.ProductCode, tmpProd.Z_Squadra__r.ProductCode);
            } else {
                mapCodProdSquadra.put(prodCode, tmpProd.Z_Squadra__r.ProductCode);
            }

        } //if(!isGroupByGruppo)

    }

    //Imposta la squadra di appartenenza dei prodotti sulle righe offerta
    void raggruppaSquadreRigheOfferta(Savepoint sp, Map<String, Z_Gruppo_offerta__c> mapNameGrpOff,
            Map<String, Z_Gruppo_offerta__c> mapSquadraGruppo,
            Map<String, String> mapCodProdSquadra) {

        if (!isGroupByGruppo) { //RAGGRUPPAMENTO PER SQUADRA

            List<Z_Gruppo_offerta__c> listSquadre = new List<Z_Gruppo_offerta__c>();
            listSquadre.addAll(mapSquadraGruppo.values());

            //Inserimento e recupero gruppi squadre se non censiti sull'offerta
            if (!listSquadre.isEmpty()) {
                sp = Database.setSavepoint();
                insert listSquadre;

                loadPickListGruppi();

                //Aggiungo le squadre alla mappa generale dei gruppi
                for (Z_Gruppo_offerta__c grp : listSquadre) {
                    mapNameGrpOff.put(grp.Name, grp);
                }
            } //if(!listSquadre.isEmpty())

            System.debug('### mapNameGrpOff.keySet() ' + mapCodProdSquadra.keySet());
            Z_Gruppo_offerta__c tmpGrp;

            //Aggancio le righe alle squadre
            for (String prodCode : mapCodProdSquadra.keySet()) {

                System.debug('### prodCode ' + prodCode);
                System.debug('### mapCodProdSquadra.get(prodCode) ' + mapCodProdSquadra.get(prodCode));
                System.debug('### mapNameGrpOff.keySet() ' + mapNameGrpOff.keySet());

                //Determino il gruppo
                //tmpGrp = mapSquadraGruppo.get(mapCodProdSquadra.get(prodCode));
                tmpGrp = mapNameGrpOff.get(mapCodProdSquadra.get(prodCode));
                System.debug('### tmpGrp ' + tmpGrp);
                System.debug('### mapProdCodeRigaOff.keySet() ' + mapProdCodeRigaOff.keySet());

                if (tmpGrp != null) {
                    //Scorro le righe dell'offerta del prodotto per legarle al gruppo
                    System.debug('**** - prodCode ' + prodCode);
                    System.debug('**** - mapProdCodeRigaOff.get(prodCode) ' + mapProdCodeRigaOff.get(prodCode));
                    for (Z_RigaOfferta__c rigaOff : mapProdCodeRigaOff.get(prodCode)) {
                        rigaOff.Z_GruppOfferta__c = tmpGrp.Id;
                    }
                }
            } //for(String prodCode: mapCodProdSquadra.keySet())

        } //if(!isGroupByGruppo)

    }

    //19/04/2013:Aborsani: creato metodo per semplificare la valorizzazione degli importi anche
    //                      nel caso di prodotti varianti
    void setPrezzoListinoFisso(SObject sObj, Product2 tmpProd, List<PricebookEntry> listPbs, Boolean isVariante, Product2 prdOrig, Decimal variazione) {

        System.debug('$$$ isVariante ' + isVariante + '\ntmpProd ' + tmpProd + '\nprdOrig ' + prdOrig + '\npbFornit ' + pbFornit);

        Z_RigaOfferta__c rigaOff;
        Z_ArticoloTestaletto__c artTest;

        Boolean isRigaOff = sObj instanceof Z_RigaOfferta__c;

        if (isRigaOff) {
            rigaOff = (Z_RigaOfferta__c) sObj;
        } else {
            artTest = (Z_ArticoloTestaletto__c) sObj;
        }

        //if(!tmpProd.ProductCode.startsWith(prodCS.Z_CodProdFornitori__c)){    //Prodotto NON associato al listino fornitori
        if (!tmpProd.Z_NON_BT_LG__c) {

            if (!isListinoGG) {   //Il listino sull'offerta NON e' GG

                for (PricebookEntry pbe : listPbs) {

                    if (!pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG) && (pbFornit == null || (pbFornit != null && pbe.Pricebook2Id != pbFornit.Id))) {

                        //system.debug('$$$ pbe.Id '+pbe.Id+ ' - pbe.Pricebook2.Name '+pbe.Pricebook2.Name+ ' - pbe.UnitPrice '+pbe.UnitPrice);

                        if (isRigaOff) {
                            rigaOff.Z_PrezzoListinoFisso__c = pbe.UnitPrice * (1 * variazione);
                        } else {
                            artTest.Z_PrezzoListino__c = pbe.UnitPrice * (1 * variazione);
                        }

                    } else
                            if (pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG)) {    //Prezzo del listino GG

                                System.debug('$$$ pbe.Pricebook2.Name ' + pbe.Pricebook2.Name);

                                if (isRigaOff) {
                                    rigaOff.Z_ListinoGG_Fisso__c = pbe.UnitPrice * (1 * variazione);
                                } else {
                                    artTest.Z_PrezzoListinoGG__c = pbe.UnitPrice * (1 * variazione);
                                }
                            }
                }
            } else {
                //Il listino sull'offerta e' GG
                for (PricebookEntry pbe : listPbs)//tmpProd.PriceBookEntries)
                {
                    if (pbe.Pricebook2Id != pbFornit.Id) {  //Esclusione listino fornitori
                        //Prezzo del listino GG
                        if (isRigaOff) {

                            rigaOff.Z_PrezzoListinoFisso__c = pbe.UnitPrice * (1 * variazione);
                            rigaOff.Z_ListinoGG_Fisso__c = pbe.UnitPrice * (1 * variazione);
                            break;
                        } else {

                            artTest.Z_PrezzoListino__c = pbe.UnitPrice * (1 * variazione);
                            artTest.Z_PrezzoListinoGG__c = pbe.UnitPrice * (1 * variazione);
                            break;
                        }
                    }
                }
            } //else if(!isListinoGG)

        } else {

            //Prodotto associato al listino fornitori
            for (PricebookEntry pbe : listPbs)//tmpProd.PriceBookEntries)
            {
                if (pbe.Pricebook2Id == pbFornit.Id) {

                    if (isRigaOff) {
                        rigaOff.Z_PrezzoListinoFisso__c = pbe.UnitPrice * (1 * variazione);
                    }  //Prezzo del listino fornitori
                    else {
                        artTest.Z_PrezzoListino__c = pbe.UnitPrice * (1 * variazione);
                    }
                } else
                        if (pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG)) {    //Prezzo del listino GG

                            if (isRigaOff) {
                                rigaOff.Z_ListinoGG_Fisso__c = pbe.UnitPrice * (1 * variazione);
                            } else {
                                artTest.Z_PrezzoListinoGG__c = pbe.UnitPrice * (1 * variazione);
                            }
                        }
            }

        } //if(!tmpProd.ProductCode.startsWith(prodCS.Z_CodProdFornitori__c))

        //31/07/2013:ABorsani: rimosso controllo variante
        //if(isVariante)
        //31/07/2013:ABorsani: il costo viene applicato con la variante solo quando non valorizzato
        if (rigaOff != null) {
            rigaOff.Z_Costo__c = rigaOff.Z_Costo__c == null ? ((prdOrig.Z_Costo_produzione__c != null ? (prdOrig.Z_Costo_produzione__c * (1 * variazione)) : 0)) : rigaOff.Z_Costo__c;
        } else {
            artTest.Z_Costo__c = artTest.Z_Costo__c == null ? ((prdOrig.Z_Costo_produzione__c != null ? (prdOrig.Z_Costo_produzione__c * (1 * variazione)) : 0)) : artTest.Z_Costo__c;
        }

    }

    //19/04/2013:Aborsani: creato metodo per semplificare la valorizzazione degli importi anche
    //                      nel caso di prodotti varianti
    void setPrezzoListinoVariabile(Z_RigaOfferta__c rigaOff, Product2 tmpProd, List<Z_PriceBookEntry__c> listEstPbs, Boolean isVariante, Product2 prdOrig, Decimal variazione) {

        //system.debug('$$$ isVariante '+isVariante+'\ntmpProd '+tmpProd+'\nprdOrig '+prdOrig+'\npbFornit '+pbFornit);

        //if(!tmpProd.ProductCode.startsWith(prodCS.Z_CodProdFornitori__c)){
        if (!tmpProd.Z_NON_BT_LG__c) {

            if (!isListinoGG) {   //Il listino sull'offerta NON e' GG

                for (Z_PriceBookEntry__c pbeEx : listEstPbs)//tmpProd.Estensioni_prezzi_prodotti__r)
                {
                    if (!pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG) && (estListinoFornit == null || (estListinoFornit != null && pbeEx.Z_Listino__c != estListinoFornit.Id))) {
                        rigaOff.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c * (1 * variazione);
                    } else if (pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG)) {
                        rigaOff.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c * (1 * variazione);
                    }
                }
            } else

            //Il listino sull'offerta e' GG
            {
                for (Z_PriceBookEntry__c pbeEx : listEstPbs)//tmpProd.Estensioni_prezzi_prodotti__r)
                {
                    if (pbeEx.Z_Listino__c != estListinoFornit.Id) {
                        rigaOff.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c * (1 * variazione);
                        rigaOff.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c * (1 * variazione);
                        break;
                    }
                }
            }
        } else {

            //Prodotto associato al listino fornitori
            for (Z_PriceBookEntry__c pbeEx : listEstPbs)//tmpProd.Estensioni_prezzi_prodotti__r)
            {
                if (pbeEx.Z_Listino__c == estListinoFornit.Id) {
                    rigaOff.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c * (1 * variazione);    //Prezzo del listino fornitori
                } else if (pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG)) {
                    rigaOff.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c * (1 * variazione);
                }
            }
        }

        //31/07/2013:ABorsani: rimosso controllo variante
        //if(isVariante)
        //31/07/2013:ABorsani: il costo viene applicato con la variante solo quando non valorizzato
        rigaOff.Z_CostoUdM__c = (prdOrig.Z_CostoUnitario__c != null ? (prdOrig.Z_CostoUnitario__c * (1 * variazione)) : 0);

    }

    //Ricarica la picklist dei gruppi a cui legare le righe
    void loadPickListGruppi() {

        currentGroupList.clear();
        currentGroupList.add(new SelectOption('', 'Nuovo'));

        isNewgroup = true;
        for (Z_Gruppo_offerta__c grpOff : [SELECT Name FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c = :idOff]) {
            currentGroupList.add(new SelectOption(grpOff.Name, grpOff.Name));
            if (grpOff.Name == currentGroupSelected) isNewgroup = false;
        } //for(Z_Gruppo_offerta__c grpOff:

        //system.debug('$$$ currentGroupSelected '+currentGroupSelected+ ' - isNewgroup '+isNewgroup);
    }

    public void selectGroup() {

        System.debug('### currentGroupSelected:' + currentGroupSelected);
        if (currentGroupSelected == null) {
            isNewgroup = true;
        } else {
            isNewgroup = false;newGrpOff.Name = '';
        }

    }

    public void EnableGrouping() {

        isGroupByGruppo = groupBySelected == '' + groupBy.Personalizzata;

    }

    //Metodo utilizzato per indicare i prodotti inesistenti o non associati al listino
    // per i messaggi di errore
    //MRicotta Commentato in quanto non veniva richiamato 09/12/2021
    /*String retrieveMissingProduct() {

        String msg;
        Boolean isFirstProd = true;

        for (String prodCode : setProdCode) {
            if (!isFirstProd) {
                msg += ',' + (prodCode != null && prodCode.trim() != '' ? '[' + prodCode + ']' : '[<Non specificato>]');
            } else {
                msg = prodCode != null && prodCode.trim() != '' ? '[' + prodCode + ']' : '[<Non specificato>]';
                isFirstProd = false;
            }
        }

        return msg;
    }*/

    //11/07/2013:ABorsani:segnalo codici tipre non validi
    void checkMissingCodTipre() {

        String msg;
        Boolean isFirstProd = true;

        for (String codTipre : setCodTipre) {
            if (!isFirstProd) {
                msg += ',' + (codTipre != null && codTipre.trim() != '' ? '[' + codTipre + ']' : '[<Non specificato>]');
            } else {
                msg = codTipre != null && codTipre.trim() != '' ? '[' + codTipre + ']' : '[<Non specificato>]';isFirstProd = false;
            }
        }

        if (msg != null) SystemMessage.messageWarning('Non sono stati trovati i seguenti codici tipre ' + msg);
    }

    //25/07/2013:ABorsani:segnalo articoli testaletto non validi
    void checkMissingArtTestaletto(Set<String> setProdCodeMissing) {

        String msg;
        Boolean isFirstProd = true;

        for (String prodCode : setProdCodeMissing) {
            if (!isFirstProd) {
                msg += ',' + (prodCode != null && prodCode.trim() != '' ? '[' + prodCode + ']' : '[<Non specificato>]');
            } else {
                msg = prodCode != null && prodCode.trim() != '' ? '[' + prodCode + ']' : '[<Non specificato>]';isFirstProd = false;
            }
        }

        if (msg != null) SystemMessage.messageWarning('Non sono stati trovati i seguenti articoli ' + msg);
    }


    //Legge la riga del file al termine della conversione in UTF-8
    String readRow(String row, Integer index, Integer righeHeaderDaIgnorare, Integer numMaxRighe,
            String rigaOffObjName, String grpOffObjName, Z_Configuration_Fields_Details__c tmpConfigField,
            Map<Integer, Z_Configuration_Fields_Details__c> mappaCampiSep, Map<String, Set<String>> mapCodProdVersion,
            Map<String, Z_Gruppo_offerta__c> mapGrpOffInfo, List<Object> listObjValue, String grpNameAdded,
            List<Z_RigaOfferta__c> vRighe, Map<String, List<Z_Configuration_Fields_Details__c>> mappaCampiPosizione, List<String> listProdCode, List<String> listCodTipre) {

        SObject sObjRigaOff;
        SObject sObjGrpOff;
        Boolean skipRiga = false;
        String[] riga;
        String nomeApiCampo;

        String retVal = '';

        //Scorro una prima volta il file affinché verifico la correttezza dei campi e il riferimento
        // a prodotti e campi
        //for(String row: listRows)

        //index ++;

        //Salto le righe che non devo leggere
        if (index <= righeHeaderDaIgnorare) {//(totalRows - index< righeFooterDaIgnorare)){
            System.debug('### salto riga ' + index);//+ ' - totalRows '+totalRows+' - righeFooterDaIgnorare '+righeFooterDaIgnorare);
            //continue;
            return '';
        } else
                if (numMaxRighe != -1 && index > numMaxRighe) {

                    SystemMessage.messageWarning('Elaborazione file limitata per raggiungimento numero massimo di righe presunte nel file: [' + numMaxRighe +
                            ']. Verificare l\'effettiva importazione delle righe previste. In caso di necessita\' contattare l\'amministratore del sistema');
                    //break;
                    return retVal;
                }
        System.debug('### row: ' + row);

        //********* Controllo la configurazione del file

        //...se è un file CSV separato da un carattere
        if (config.Z_Tipologia_separazione__c == 'Separatore') {

            String tmpSep = String.escapeSingleQuotes(config.Z_Separatore__c);
            skipRiga = false;

            //system.debug('### tmpSep '+tmpSep+ ' (tmpSep==\'|\') '+(tmpSep=='|'));
            if (tmpSep == '|') {
                tmpSep = '\\|';
            }

            riga = row.split(tmpSep);

            sObjRigaOff = new Z_RigaOfferta__c();
            sObjRigaOff.put('CreatedFromFile__c',true); //MRicotta BICSWT-1218

            sObjGrpOff = new Z_Gruppo_offerta__c();

            //Viene creata la mappa
            Integer totCols = riga.size();

            //Verifico se la riga debba essere ignorata in quanto separatrice di linee
            if (!config.Z_LineeSeparate__c || (config.Z_LineeSeparate__c && !riga[0].startsWith(tmpSep))) {

                //system.debug('### totCols '+totCols);
                //Scorro le colonne della singola riga
                for (Integer i = 0; i < totCols; i++) {

                    //Recupero le informazioni relative al campo
                    //String labelCampoCfg = mappaCampiSep.get(i+1)
                    tmpConfigField = mappaCampiSep.get(i + 1);
                    System.debug('### tmpConfigField: ' + tmpConfigField);

                    if (tmpConfigField != null) {

                        String labelCampoCfg = tmpConfigField.Z_Tipo_campo__c;
                        if (labelCampoCfg != null) {

                            //05/09/2017:ABorsani:aggiunta distinzione fra campi riga offerta e gruppo offerta per
                            //              CRM-793:Configurazione Import nuovo file da tipre con campi per nuovo pricing
                            nomeApiCampo = !tmpConfigField.Z_CampoGruppoOfferta__c ?
                                    mCampiRigaOfferta.get(labelCampoCfg) :
                                    mCampiGrpOff.get(labelCampoCfg);

                            if (nomeApiCampo == null) {
                                SystemMessage.messageError('Errore configurazione mappatura campi. ' +
                                        'Etichetta [' + labelCampoCfg + '] non individua alcun campo fisico su "' +
                                        (!tmpConfigField.Z_CampoGruppoOfferta__c ?
                                                Schema.SObjectType.Z_RigaOfferta__c.getLabel() :
                                                Schema.SObjectType.Z_Gruppo_offerta__c.getLabel()
                                        ) +
                                        '".Contattare l\'amministratore.');
                                return null;
                            }
                            //

                            Object value;
                            listObjValue.clear();

                            //Prepara gli oggetti per il caricamento in SF
                            if (!elaboraSObjects(tmpConfigField, rigaOffObjName, grpOffObjName,
                                    sObjRigaOff, sObjGrpOff, nomeApiCampo, value,
                                    riga, riga[i], index, mapCodProdVersion, mapGrpOffInfo, listObjValue, listProdCode, listCodTipre)) {
                                return null;
                            }

                            //system.debug('$$$ listObjValue[0] '+listObjValue[0]+ ' - value '+value+' - tmpConfigField '+tmpConfigField);
                            //
                            //1) Qualora il campo sia stato identificato fra quelli per saltare la riga
                            //2) il campo risulta effettivamente vuoto
                            //  allora la riga sarà ignorata
                            if (tmpConfigField.Z_SaltaRiga__c && (listObjValue[0] == null || ((String) listObjValue[0]).trim() == '')) {
                                skipRiga = true;
                                //break;

                            }
                        } //if(labelCampoCfg!=null)
                    } //if(tmpConfigField!=null)
                } //for(Integer i=0; i<totCols;i++)
                System.debug('### sObjRigaOff: ' + sObjRigaOff);

                if (!skipRiga) {  //Se la riga è valida, viene aggiunta fra quelle da inserire

                    Z_RigaOfferta__c ro = (Z_RigaOfferta__c) sObjRigaOff;
                    ro.Z_Offerta__c = offertaCtrl.Id;

                    //Qualora il nome del gruppo non fosse presente nel file
                    // raggruppo le righe con una chiave fittizia
                    if (!config.Z_Linea_inclusa_nel_file__c) {

                        if (!mapGroupRigaOff.containsKey(grpNameAdded)) {
                            mapGroupRigaOff.put(grpNameAdded, new List<Z_RigaOfferta__c>{
                                    (Z_RigaOfferta__c) sObjRigaOff
                            });
                        } else {
                            mapGroupRigaOff.get(grpNameAdded).add((Z_RigaOfferta__c) sObjRigaOff);
                        }

                    }
                    vRighe.add(ro);

                    //05/09/2017:ABorsani:aggiunto per CRM-793:Configurazione Import nuovo file da tipre con campi per nuovo pricing
                    if (!mapGrpFields.containsKey(grpNameAdded)) {
                        mapGrpFields.put(grpNameAdded, (Z_Gruppo_offerta__c) sObjGrpOff);
                    }
                    //
                }
            } //if(!config.Z_LineeSeparate__c || (config.Z_LineeSeparate__c && !riga[0].startsWith(tmpSep))))  \\config.Z_SeparatoreLinea__c)))

        } //if(config.Z_Tipologia_separazione__c=='Separatore')
        else if (config.Z_Tipologia_separazione__c == 'Posizionale') {
            //system.debug('### Lunghezza Riga: '+row.length());
            sObjRigaOff = new Z_RigaOfferta__c();
            sObjRigaOff.put('CreatedFromFile__c',true); //MRicotta BICSWT-1218
            sObjGrpOff = new Z_Gruppo_offerta__c();
            skipRiga = false;
            Object value;
            Boolean isNewLinea = false;

            System.debug('$$$ mappaCampiPosizione.keyset() ' + mappaCampiPosizione.keySet());

            for (String s : mappaCampiPosizione.keySet())
            //08/10/2018:ABorsani:aggiunto per distinguere i campi con la stessa etichetta
            {
                for (Z_Configuration_Fields_Details__c cfd : mappaCampiPosizione.get(s)) {

                    //08/10/2018:ABorsani: sostituita
                    tmpConfigField = cfd;//mappaCampiPosizione.get(s);
                    //

                    Integer posizioneStart = Integer.valueOf(tmpConfigField.Z_Posizione_iniziale__c);
                    Integer lunghezza = Integer.valueOf(tmpConfigField.Z_Lunghezza__c);
                    Integer posizioneEnd = posizioneStart + lunghezza;

                    //05/09/2017:ABorsani:aggiunta distinzione riga-gruppo per
                    //                      CRM-793:Configurazione Import nuovo file da tipre con campi per nuovo pricing
                    //nomeApiCampo = mCampiRigaOfferta.get(s);
                    nomeApiCampo = !tmpConfigField.Z_CampoGruppoOfferta__c ?
                            mCampiRigaOfferta.get(s) :
                            mCampiGrpOff.get(s);
                    //
                    listObjValue.clear();

                    System.debug('### Campo: ' + s + ' - nomeApiCampo: ' + nomeApiCampo
                            + ' - PosizioneStart: ' + posizioneStart + ' - Lunghezza: ' + lunghezza
                            + ' - PosizioneEnd: ' + posizioneEnd + '\n### row.length() ' + row.length() + '\nrow ' + row);
                    //+' - row.substring(posizioneStart,posizioneEnd): '+row.substring(posizioneStart,posizioneEnd));

                    String separatoreLinea = config.Z_SeparatoreLinea__c != null ? config.Z_SeparatoreLinea__c : '';

                    //Verifico se la riga debba essere ignorata in quanto separatrice di linee
                    if (!config.Z_LineeSeparate__c || (//config.Z_LineeSeparate__c && !sVal.startsWith(separatoreLinea) ||
                            (config.Z_LineeSeparate__c && !row.startsWith(config.Z_PrefissoLinea__c)))) {

                        //05/09/2017:ABorsani:aggiunta distinzione riga-gruppo per
                        //                  CRM-793:Configurazione Import nuovo file da tipre con campi per nuovo pricing
                        if (nomeApiCampo == null) {
                            SystemMessage.messageError('Errore configurazione mappatura campi. ' +
                                    'Etichetta [' + s + '] non individua alcun campo fisico su "' +
                                    (!tmpConfigField.Z_CampoGruppoOfferta__c ?
                                            Schema.SObjectType.Z_RigaOfferta__c.getLabel() :
                                            Schema.SObjectType.Z_Gruppo_offerta__c.getLabel()
                                    ) +
                                    '".Contattare l\'amministratore.');
                            return null;
                        }
                        //

                        if (posizioneEnd > row.length()) {
                            posizioneEnd = row.length();
                        }

                        String sVal = String.valueOf(row.substring(posizioneStart, posizioneEnd)).trim();

                        //Prepara gli oggetti per il caricamento in SF
                        if (!elaboraSObjects(tmpConfigField, rigaOffObjName, grpOffObjName,
                                sObjRigaOff, sObjGrpOff, nomeApiCampo, value,
                                riga, sVal, index, mapCodProdVersion, mapGrpOffInfo, listObjValue, listProdCode, listCodTipre)) {
                            return null;
                        }

                        //system.debug('$$$ listObjValue[0] '+listObjValue[0]+' - value '+value+ ' - tmpConfigField '+tmpConfigField);
                        //
                        //1) Qualora il campo sia stato identificato fra quelli per saltare la riga
                        //2) il campo risulta effettivamente vuoto
                        //  allora la riga sarà ignorata
                        if (tmpConfigField.Z_SaltaRiga__c && (listObjValue[0] == null || ((String) listObjValue[0]).trim() == '')) {
                            skipRiga = true;
                            //break;
                            return retVal;
                        }

                    } //if(!config.Z_LineeSeparate__c || (config.Z_LineeSeparate__c && !sVal.startsWith(config.Z_SeparatoreLinea__c)))
                    else {

                        if (config.Z_LineeSeparate__c && row.startsWith(config.Z_PrefissoLinea__c) && isGroupByGruppo) {

                            String lineaGrp = row.replace(config.Z_PrefissoLinea__c, '').trim();
                            lastGrp = lineaGrp;
                            isNewLinea = true;
                            mapGroupRigaOff.put(lineaGrp, new List<Z_RigaOfferta__c>{
                            });

                            if (!setGroupName.contains(lineaGrp)) {
                                setGroupName.add(lineaGrp);
                            }

                            skipRiga = true;
                            return retVal;
                        } else {

                            skipRiga = true;
                            //break;
                            return retVal;
                        }
                    }
                }
            }

            if (!skipRiga) {

                System.debug('$$$ sObjGrpOff ' + sObjGrpOff);
                System.debug('$$$ json sObjGrpOff ' + JSON.serializePretty(sObjGrpOff));

                //Qualora il nome del gruppo non fosse presente nel file
                // raggruppo le righe con una chiave fittizia
                if (!config.Z_Linea_inclusa_nel_file__c) {
                    //system.debug('### linea non inclusa: mapGroupRigaOff '+mapGroupRigaOff+ ' - grpNameAdded '+grpNameAdded);

                    if (!mapGroupRigaOff.containsKey(grpNameAdded)) {
                        mapGroupRigaOff.put(grpNameAdded, new List<Z_RigaOfferta__c>{
                                (Z_RigaOfferta__c) sObjRigaOff
                        });
                    } else {
                        mapGroupRigaOff.get(grpNameAdded).add((Z_RigaOfferta__c) sObjRigaOff);
                    }

                } else {

                    //23/04/2013:ABorsani: verifico se la riga elaborata non è un gruppo per poterla
                    //                      associare al gruppo da creare
                    if (config.Z_LineeSeparate__c && !isNewLinea && isGroupByGruppo) {
                        mapGroupRigaOff.get(lastGrp).add((Z_RigaOfferta__c) sObjRigaOff);
                    }
                }

                Z_RigaOfferta__c ro = (Z_RigaOfferta__c) sObjRigaOff;
                ro.Z_Offerta__c = offertaCtrl.Id;

                //05/09/2017:ABorsani:aggiunto per CRM-793:Configurazione Import nuovo file da tipre con campi per nuovo pricing
                if (!mapGrpFields.containsKey(grpNameAdded)) {
                    mapGrpFields.put(grpNameAdded, (Z_Gruppo_offerta__c) sObjGrpOff);
                }
                //

                vRighe.add(ro);
            } //if(!skipRiga)
        } //if(config.Z_Tipologia_separazione__c=='Posizionale')
        //} //for(String row: document.Body.toString().split('\n'))

        return retVal;
    }

    //14/01/2013:ABorsani: predispone le righe del file da importare per l'importazione in SF
    Boolean elaboraSObjects(Z_Configuration_Fields_Details__c tmpConfigField, String rigaOffObjName, String grpOffObjName,
            SObject sObjRigaOff, SObject sObjGrpOff, String nomeApiCampo, Object value, String[] riga,
            String cellValue, Integer rowIndex, Map<String, Set<String>> mapCodProdVersion,
            Map<String, Z_Gruppo_offerta__c> mapGrpOffInfo, List<Object> listObjValue, List<String> listProdCode, List<String> listCodTipre) {

        Boolean retVal = true;

        String tmpString;

        //03/10/2012:ABorsani: verifico se il campo debba essere inserito sul gruppo anziché sulla riga
        if (tmpConfigField.Z_CampoGruppoOfferta__c) {

            //Data l'etichetta del campo ricavo il nome e invoco la funzione che mi restituisce
            //il valore nel formato del campo
            value = formatValueField(grpOffObjName, nomeApiCampo, cellValue);
            sObjGrpOff.put(nomeApiCampo, value);

        } else {

            //Data l'etichetta del campo ricavo il nome e invoco la funzione che mi restituisce
            //il valore nel formato del campo
            //system.debug('### cellValue '+cellValue);
            value = formatValueField(rigaOffObjName, nomeApiCampo, cellValue);

            //Campo appartenente alla riga offerta

            if (nomeApiCampo == 'z_gruppofferta__c') {

                tmpString = String.valueOf(value);
                //system.debug('### tmpString '+tmpString);
                if (tmpString != null) {
                    tmpString = tmpString.trim();
                    if (tmpString != '') {
                        setGroupName.add(tmpString);
                    }
                }

                if (!mapGroupRigaOff.containsKey(tmpString)) {
                    mapGroupRigaOff.put(tmpString, new List<Z_RigaOfferta__c>{
                            (Z_RigaOfferta__c) sObjRigaOff
                    });
                } else {
                    mapGroupRigaOff.get(tmpString).add((Z_RigaOfferta__c) sObjRigaOff);
                }

                //03/10/2012:ABorsani:gestione campi per informazioni gruppo
                if (!mapGrpOffInfo.containsKey(tmpString)) {
                    mapGrpOffInfo.put(tmpString, (Z_Gruppo_offerta__c) sObjGrpOff);
                }

            } else
                    if (nomeApiCampo == 'z_prodotto__c') {
                        //Z_RigaOfferta__c ro = (Z_RigaOfferta__c)sobj;

                        tmpString = String.valueOf(value);

                        //system.debug('### tmpString '+tmpString);
                        if (tmpString != null) {
                            tmpString = tmpString.trim();

                            Boolean isTipre = false;
                            if (codProdFornitoriFile != null && tmpString.startsWithIgnoreCase(codProdFornitoriFile)) {
                                tmpString = tmpString.replace(codProdFornitoriFile, '');
                                System.debug('$$$ tmpString ' + tmpString);
                                isTipre = true;
                            }

                            if (tmpString != '') {
                                if (!isTipre) {

                                    //system.debug('$$$ tmpString '+tmpString+
                                    //              ' - setProdCode.contains(tmpString) '+setProdCode.contains(tmpString)+' - setProdCode '+setProdCode);

                                    if (!setProdCode.contains(tmpString)) {
                                        setProdCode.add(tmpString);
                                        listProdCode.add(tmpString);
                                        System.debug('$$$ setProdCode ' + setProdCode + '\nlistProdCode ' + listProdCode);
                                    }
                                } else {

                                    if (!setCodTipre.contains(tmpString)) {
                                        setCodTipre.add(tmpString);
                                        listCodTipre.add(tmpString);
                                    }

                                }
                            }

                            //Aggiunta prefisso sul prodotto se il file non gestice i prefissi
                            //tmpString = (config.Z_PrefissoArt__c!=null? config.Z_PrefissoArt__c +tmpString : tmpString);
                            value = tmpString;

                            //system.debug('### tmpString -prefisso  '+tmpString);

                            if (!isTipre)
                            //Mappa Codice BT - Prodotto
                            {
                                if (!mapProdCodeRigaOff.containsKey(tmpString)) {
                                    mapProdCodeRigaOff.put(tmpString, new List<Z_RigaOfferta__c>{
                                            (Z_RigaOfferta__c) sObjRigaOff
                                    });
                                } else {
                                    mapProdCodeRigaOff.get(tmpString).add((Z_RigaOfferta__c) sObjRigaOff);
                                }
                            } else
                                    //Mappa Codice Tipre - Prodotto
                                    if (!mapCodTipreRigaOff.containsKey(tmpString)) {
                                        mapCodTipreRigaOff.put(tmpString, new List<Z_RigaOfferta__c>{
                                                (Z_RigaOfferta__c) sObjRigaOff
                                        });
                                    } else {
                                        mapCodTipreRigaOff.get(tmpString).add((Z_RigaOfferta__c) sObjRigaOff);
                                    }
                        }

                    } else {
                        sObjRigaOff.put(nomeApiCampo, value);
                    }

            //11/01/2013:ABorsani:caricamento prodotti di tipo variante
            if (tmpConfigField.Z_CampoCorrelato__c != null) {
                if (nomeApiCampo == 'z_prodotto__c' && value != null && value != '' && !checkProdotti(nomeApiCampo, riga, tmpConfigField, value, rowIndex, mapCodProdVersion, listProdCode)) {
                    retVal = false;
                } else if (nomeApiCampo == 'Z_DimA__c' || nomeApiCampo == 'Z_DimB__c' || nomeApiCampo == 'Z_DimC__c' || nomeApiCampo == 'Z_NumFinestre__c' || nomeApiCampo == 'Z_NoteFinestre__c') retVal = gestisciCampiSW(sObjRigaOff, nomeApiCampo, riga, tmpConfigField, value, rowIndex);
            }


        } //else di if(tmpConfigField.Z_CampoGruppoOfferta__c)

        listObjValue.add(value);

        return retVal;
    }

    //14/01/2013:ABorsani: predispone i prodotti in strutture dati per effettuare il controllo
    //                     sull'esistenza dei prodotti e delle varianti
    Boolean checkProdotti(String nomeApiCampo, String[] riga, Z_Configuration_Fields_Details__c tmpConfigField, Object value, Integer index, Map<String, Set<String>> mapCodProdVersion, List<String> listProdCode) {

        Boolean retVal = true;
        System.debug('riga ' + riga);
        System.debug('tmpConfigField.Z_CampoCorrelato__c ' + tmpConfigField.Z_CampoCorrelato__c);
        String oldCodProd = String.valueOf(riga[Integer.valueOf(tmpConfigField.Z_CampoCorrelato__c) - 1]);
        oldCodProd = oldCodProd.trim();
        oldCodProd = (config.Z_PrefissoArt__c != null && oldCodProd != null && oldCodProd != '' ? config.Z_PrefissoArt__c + oldCodProd : oldCodProd);

        String newCodProd = (value != null ? String.valueOf(value).trim() : null);

        System.debug('$$$ oldCodProd [' + oldCodProd + '] - newCodProd ' + newCodProd);
        if (oldCodProd != '') {

            if (newCodProd != oldCodProd) {

                //Verifico che l'originale esista nell'elenco globale dei prodotti
                if (!setProdCode.contains(oldCodProd)) {
                    setProdCode.add(oldCodProd);listProdCode.add(oldCodProd);
                }

                //Mappa <codice variante>, <lista codice prodotto originale>
                if (!mapCodProdVersion.containsKey(newCodProd)) {
                    mapCodProdVersion.put(newCodProd, new Set<String>{
                            oldCodProd
                    });
                } else {
                    mapCodProdVersion.get(newCodProd).add(oldCodProd);
                }

                //system.debug('$$$ mapCodProdVersion.keySet() '+mapCodProdVersion.keySet());
                //system.debug('$$$ oldCodProd '+oldCodProd);
            } //if(newCodProd!=oldCodProd)

        } else {
            SystemMessage.messageError('Atteso codice prodotto alla riga ' + index + ' per il campo in posizione ' + Integer.valueOf(tmpConfigField.Z_CampoCorrelato__c));

            retVal = false;
        }

        //} //if(nomeApiCampo=='z_prodotto__c')

        return retVal;
    }

    //18/03/2013:ABorsani: gestisce le importazioni dei campi da file differenziati per software tecnico
    Boolean gestisciCampiSW(SObject sObjRigaOff, String nomeApiCampo, String[] riga, Z_Configuration_Fields_Details__c tmpConfigField, Object value, Integer index) {

        Boolean retVal = true;

        String[] listFieldCorr = tmpConfigField.Z_CampoCorrelato__c.split(',');
        String fieldCorrVal;

        //Indica se il campo correlato contiene il riferimento a più campi
        Boolean isMultiple = false;
        if (listFieldCorr.size() == 1) {
            fieldCorrVal = String.valueOf(riga[Integer.valueOf(tmpConfigField.Z_CampoCorrelato__c) - 1]).trim();
        } else {
            isMultiple = true;
        }

        if (config.Name == 'PSZ') {

            if (nomeApiCampo == 'Z_DimA__c' || nomeApiCampo == 'Z_DimB__c' || nomeApiCampo == 'Z_DimC__c') {

                if (!isMultiple) {

                    //DimA<-->Lunghezza Treccia; DimB<-->Lunghezza Terminale; DimC<-->Lunghezza Guaina
                    if (fieldCorrVal != '' && fieldCorrVal != '0') sObjRigaOff.put(nomeApiCampo, Double.valueOf(fieldCorrVal));

                } else {
                    //Campo correlato contiene il riferimento a più campi: il primo campo valorizzato vince sugli altri

                    for (String fieldPos : listFieldCorr) {

                        fieldCorrVal = String.valueOf(riga[Integer.valueOf(fieldPos.trim()) - 1]).trim();

                        if (fieldCorrVal != '' && fieldCorrVal != '0') {
                            sObjRigaOff.put(nomeApiCampo, Double.valueOf(fieldCorrVal));break;
                        }
                    }
                }

            } else
                    if (nomeApiCampo == 'Z_NumFinestre__c') {

                        //Qualora fosse null, nel metodo "elaboraSObjects" il campo viene già popolato
                        //15/04/2013:ABorsani: conversione flag "S" in "Y" per esportazione su risolutore
                        if (fieldCorrVal != '' && fieldCorrVal != '0') sObjRigaOff.put(nomeApiCampo, (fieldCorrVal == 'S' ? 'Y' : fieldCorrVal));
                    } else
                            if (nomeApiCampo == 'Z_NoteFinestre__c') sObjRigaOff.put(nomeApiCampo, value + '\r\n' + fieldCorrVal);


        } else {

            if (nomeApiCampo == 'Z_DimA__c' || nomeApiCampo == 'Z_DimB__c') {
                if (fieldCorrVal != '' && fieldCorrVal != '0') {
                    sObjRigaOff.put(nomeApiCampo, Double.valueOf(fieldCorrVal));
                }
            }

        }

        return retVal;
    }

    //14/01/2013:ABorsani: rimozione righe offerta NON valide per prodotti non esistenti o varianti av
    void RimuoviRigheNonValide(Set<String> setProdCodeMissing, Map<String, Set<String>> mapCodProdVersion) {

        if (!setProdCodeMissing.isEmpty()) {

            Boolean isFirstProdMissing = true;
            String msgProdMissing;

            for (String prodCode : setProdCodeMissing) {

                if (!isFirstProdMissing)

                {
                    if (!mapCodProdVersion.containsKey(prodCode)) {
                        //Caso in cui non è previsto il caricamento di varianti
                        msgProdMissing += prodCode != '' ? (', Prodotto [' + prodCode + '] non censito in anagrafica') : ', Prodotto <non specificato>';
                    } else {

                        List<String> tmpListProd = new List<String>();

                        if (tmpListProd.size() == 1) {
                            msgProdMissing += ', non esiste il prodotto [' + tmpListProd[0] + '] per la variante [' + prodCode + ']';
                        } else {

                            Boolean firstVar = true; String varianti;

                            for (String s : tmpListProd) {
                                if (!firstVar) {
                                    varianti += '-[' + s + ']';
                                } else {
                                    varianti = '[' + s + ']';firstVar = false;
                                }
                            }

                            msgProdMissing += ', Variante [' + prodCode + '] deve avere origine da uno solo dei seguenti prodotti ' + varianti;
                        }
                    }
                } //else di if(!mapCodProdVersion.containsKey(newProdCode))

                else {

                    isFirstProdMissing = false;

                    //msgProdMissing = 'Prodotto ['+prodCode+'] non censito in anagrafica';

                    if (!mapCodProdVersion.containsKey(prodCode))
                    //Caso in cui non è previsto il caricamento di varianti
                    //msgProdMissing = 'Prodotto ['+prodCode+'] non censito in anagrafica';
                    {
                        msgProdMissing = prodCode != '' ? ('Prodotto [' + prodCode + '] non censito in anagrafica') : 'Prodotto <non specificato>';
                    } else {

                        List<String> tmpListProd = new List<String>();
                        tmpListProd.addAll(mapCodProdVersion.get(prodCode));

                        if (tmpListProd.size() == 1) {
                            msgProdMissing = 'Non esiste il prodotto [' + tmpListProd[0] + '] per la variante [' + prodCode + ']';
                        } else {

                            Boolean firstVar = true;
                            String varianti;

                            for (String s : tmpListProd) {
                                if (!firstVar) {
                                    varianti += '-[' + s + ']';
                                } else {
                                    varianti = '[' + s + ']';firstVar = false;
                                }
                            }

                            msgProdMissing = 'Variante [' + prodCode + '] deve avere origine da uno solo dei seguenti prodotti ' + varianti;
                        }
                    } //else di if(!mapCodProdVersion.containsKey(newProdCode))
                }

                mapProdCodeRigaOff.remove(prodCode);
            } //for(String prodCode: setProdCodeMissing)

            setProdCodeMissing.clear();
            SystemMessage.messageWarning(msgProdMissing);

        } //if(!setProdCodeMissing.isEmpty())

    }

    //14/01/2013: effettua il caricamento dei prodotti di tipo variante
    Map<String, String> creaProdottiVarianti(Map<String, Set<String>> mapCodProdVersion, Set<String> setProdCodeMissing, Map<String, Product2> mapProd, Set<String> setVariantiCreated) {

        Set<String> setNewProd = mapCodProdVersion.keySet().clone();
        List<String> tmpListProd = new List<String>{
        };

        Map<String, Set<String>> mapProdVarianti = new Map<String, Set<String>>();

        //Mappa utilizzata per tenere la relazione fra la variante ed il prodotto di origine
        Map<String, String> mapVariante_ProdOrig = new Map<String, String>();

        //Verifico il prodotto da caricare esiste
        for (String newProdCode : setNewProd) {

            if (mapProd.containsKey(newProdCode)) {

                List<String> tmpListProdOrig = new List<String>();
                tmpListProdOrig.addAll(mapCodProdVersion.get(newProdCode));

                if (tmpListProdOrig.size() > 1) {
                    mapProd.remove(newProdCode);setVariantiCreated.add(newProdCode);
                } else
                        //La variante già censita a sistema risulta associata ad un solo prodotto
                        //Controllo che il prodotto di origine esista
                        if (mapProd.containsKey(tmpListProdOrig[0])) {
                            mapVariante_ProdOrig.put(newProdCode, tmpListProdOrig[0]); mapCodProdVersion.remove(newProdCode);
                        } else {
                            mapProd.remove(newProdCode);setVariantiCreated.add(newProdCode);
                        }
            } else {

                //Non esiste il prodotto da caricare, quindi verifico che il prodotto
                //originale da cui creare la variante esista
                tmpListProd.addAll(mapCodProdVersion.get(newProdCode));

                if (tmpListProd.size() == 1) {

                    if (!mapProd.containsKey(tmpListProd[0])) {
                        setProdCodeMissing.add(newProdCode);
                    } else {

                        mapVariante_ProdOrig.put(newProdCode, tmpListProd[0]);

                        if (!mapProdVarianti.containsKey(tmpListProd[0])) {
                            mapProdVarianti.put(tmpListProd[0], new Set<String>{
                                    newProdCode
                            });
                        } else {
                            mapProdVarianti.get(tmpListProd[0]).add(newProdCode);
                        }
                    }
                } else
                //Significa che si tenta di creare una variante che ha origine da prodotti diversi(caso rarissimo)
                {
                    setProdCodeMissing.add(newProdCode);
                }

                tmpListProd.clear();

            } //else if(mapProd.containsKey(newProdCode))
        } //for(String newProdCode: setNewProd)

        if (!mapProdVarianti.isEmpty()) {

            //Creazione nuovi prodotti
            List<Product2> listProdVar = new List<Product2>();
            Product2 prodVar;

            //19/11/2013:ABorsani: aggiunto campi dimensioni
            for (Product2 prod : [SELECT Z_Marchio__c,Z_Sottomarchio__c,Family,RecordTypeId, ProductCode, Name,IsActive,Z_ID_Esterno__c,Z_MDN__c,Z_QMC__c,Z_Macrofamiglia__c,Z_Squadra__c,Z_Gruppo__c,Z_Sottogruppo__c,Z_SOG_EXTRA__c,Z_SOG_MARGINE__c,Z_SOG_RECUP__c,Z_Unita_Misura__c,Z_DimA_Max__c, Z_DimA_Min__c, Z_DimB_Max__c, Z_DimB_Min__c, Z_DimC_Max__c, Z_DimC_Min__c, Z_DimU_Max__c, Z_DimU_Min__c, Z_Dimensione__c FROM Product2 WHERE ProductCode IN :mapProdVarianti.keySet()]) {
                for (String newProdCode : mapProdVarianti.get(prod.ProductCode)) {

                    //prodVar                   = prod.clone(false,false);
                    prodVar = new Product2(Z_Marchio__c = prod.Z_Marchio__c,
                            Z_Sottomarchio__c = prod.Z_Sottomarchio__c, Family = prod.Family,
                            RecordTypeId = prod.RecordTypeId, Name = prod.Name,
                            IsActive = prod.IsActive, Z_ID_Esterno__c = prod.Z_ID_Esterno__c,
                            Z_MDN__c = prod.Z_MDN__c, Z_QMC__c = prod.Z_QMC__c,
                            Z_Macrofamiglia__c = prod.Z_Macrofamiglia__c, Z_Squadra__c = prod.Z_Squadra__c,
                            Z_Gruppo__c = prod.Z_Gruppo__c, Z_Sottogruppo__c = prod.Z_Sottogruppo__c,
                            Z_SOG_EXTRA__c = prod.Z_SOG_EXTRA__c, Z_SOG_MARGINE__c = prod.Z_SOG_MARGINE__c,
                            Z_SOG_RECUP__c = prod.Z_SOG_RECUP__c, Z_Unita_Misura__c = prod.Z_Unita_Misura__c,
                            Z_DimA_Max__c = prod.Z_DimA_Max__c, Z_DimA_Min__c = prod.Z_DimA_Min__c,
                            Z_DimB_Max__c = prod.Z_DimB_Max__c, Z_DimB_Min__c = prod.Z_DimB_Min__c,
                            Z_DimC_Max__c = prod.Z_DimC_Max__c, Z_DimC_Min__c = prod.Z_DimC_Min__c, Z_DimU_Max__c = prod.Z_DimU_Max__c,
                            Z_DimU_Min__c = prod.Z_DimU_Min__c, Z_Dimensione__c = prod.Z_Dimensione__c
                    );

                    prodVar.ProductCode = newProdCode;
                    prodVar.Z_ID_Esterno__c = prodVar.ProductCode;
                    prodVar.Family = prodCS.TipoProdVariante__c;
                    prodVar.IsActive = true;


                    System.debug('$$$ prodVar ' + prodVar);
                    listProdVar.add(prodVar);
                }
            } //for(String newProdCode: mapProdVarianti.get(prodCode))

            if (!listProdVar.isEmpty()) {
                insert listProdVar;

                //Aggiungo le informazioni relative alla squadra, necessaria per l'aggregazione in squadre
                Product2 origProd;

                for (Product2 prod : listProdVar) {

                    tmpListProd.addAll(mapCodProdVersion.get(prod.ProductCode));

                    origProd = mapProd.get(tmpListProd[0]);
                    prod.Z_Squadra__r = new Product2(Id = prod.Z_Squadra__c, ProductCode = origProd.Z_Squadra__r.ProductCode, Name = origProd.Z_Squadra__r.Name);

                    //Aggiungo il prodotto variante alla mappa generale dei prodotti
                    mapProd.put(prod.ProductCode, prod);

                    tmpListProd.clear();
                } //for(Product2 prod: listProdVar)
            } //if(!listProdVar.isEmpty())

            mapProdVarianti.clear();
        } //if(!mapProdVarianti.isEmpty())

        return mapVariante_ProdOrig;
    }

   /* public static void fakeTest() {
        Integer i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
        i = 0;
    }*/
}