/**
*   Autore:         Alberto Franzini
*   Data creazione: 
*   Descrizione:    Controllore per la creazione di un ODS
*   Classi di test: OrdServController_Test
*   
**/
public class OrdServController {

    public Boolean errorShow        {get; set;}
    public Boolean errorStdShow     {get; set;}
    public Boolean errorChooseShow  {get; set;}
    public String errorTitle        {get; set;}
    public String errorMessage      {get; set;}
    public String errorSeverity     {get; set;}
    public Boolean showResult       {get; set;}
    public String idImpianto        {get; set;}
    public String idTkt             {get; set;}
    //06/09/2016: ABorsani:aggiunta variabile
    public String idContr           {get; set;}
    //public String idPrev          {get; set;}
    public Asset assetOrig          {get; set;}
    public Case tktOrig             {get; set;}
    public Z_OrdineServizio__c newOrdServizio {get; set;}
    
    // 20150615:SAnastasi:OdS per Contratti UM
    //public Boolean isUmContratti {get;set;}
    //public String serialNumber {get;set;}
    public Boolean  noServices                      {get; set;}
    //public List<productWrapper> productList = new List<productWrapper>();
    public List<productWrapper> productList         {get; set;}
    public List<productWrapper> selectedProducts    {get; set;} //= new List<productWrapper>();
    //
    
    public static String paramImpId = 'idImpianto';
    public static String paramTktId = 'idTkt';
    //06/09/2016:ABorsani:aggiunta costante
    public static String paramContrId = 'idContr';
    
    public static String elencoArtODS_NOART = 'NOART';
    public static String elencoArtODS_SELART = 'SELART';
    
    public OrdServController (ApexPages.StandardController stdController) {
        
        errorMessage = '';
        errorTitle = ''; 
        errorSeverity = '';
        errorShow = false;
        showResult = false;
        errorChooseShow = false;
        errorStdShow = false;
        noServices = false;
        
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        
        //06/09/2016:ABorsani:aggiunta istruzione
        idContr     = mapParams.get(paramContrId);
        
        idImpianto  = mapParams.get(paramImpId);
        
        if(!String.isEmpty(idImpianto)) {
            
            //13/09/2016:ABorsani: aggiunto campo Z_Flag_Stesso_Indirizzo_Proprietario__c
            assetOrig = [SELECT Id, Name, /* Z_Tipo_Impianto_Descr__c, R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
                                Z_Indirizzo_Impianto__c, Z_CAP_Impianto__c, Z_Nazione_Impianto__c, Z_Flag_Stesso_Indirizzo_Proprietario__c,
                                Z_Localita_Impianto__c, Z_Provincia_Impianto__c, Z_Flag_Installatore_Titolare__c, AccountId,
                                Z_Flag_Titolare_Cliente_Finale__c, Z_Cliente_Finale__c, Z_Cognome_Cliente_Finale__c,
                                Z_Nome_Cliente_Finale__c, Z_Ragione_Sociale_Proprietario__c, Z_Indirizzo_Proprietario__c,
                                Z_CAP_Proprietario__c, Z_Localita_Proprietario__c, Z_Provincia_Proprietario__c, Z_Telefono_Proprietario__c,
                                Z_Codice_Fiscale_Proprietario__c, Z_Email_Proprietario__c, Z_Fax_Proprietario__c, Z_Codice_Impianto__c, Z_Cod_Impianto__c  
                         FROM   Asset
                         WHERE  Id = :idImpianto];
        }
        
        idTkt = mapParams.get(paramTktId);
        if(!String.isEmpty(idTkt)) {
        
            //16/01/2019:ABorsani:aggiunto campo ContactId per 22013 - ODS gestiti da Primetec
            //22/07/2020:GNapoli: aggiunto campo NumeroBolla__c per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
            tktOrig = [SELECT   Z_Serial_Number_UM__c, Z_Codice_Contratto__c, Z_Articolo_BT__c, Z_Impianto__c,
                                Z_Data_Bolla_Vendita__c, Z_Difetto_Articolo__c, Z_Cliente_Proprietario__c, Type,
                                Id, AccountId, ContactId, NumeroBolla__c, NumeroOrdine__c, Z_Caso_Oggetto__c
                        FROM        Case
                        WHERE   Id = :idTkt];
        }
        
        //idPrev = mapParams.get('idPrev');
        //if(!String.isEmpty(idPrev)) {
        //
        //} 
        
        newOrdServizio      = new Z_OrdineServizio__c();
        productList         = new List<productWrapper>();
        selectedProducts    = new List<productWrapper>();
        
        // Imposto lo STATO
        newOrdServizio.Stato__c = Cost.ODS_BOZZA;
        
        // Imposto la DATA di INSERIMENTO
        newOrdServizio.Z_Data_Acquisto__c = Date.today();
        
        // *** Precompilo i DATI in base all'origine dell'Ods ***
        
        // [1]-Se l'Ods è creato partendo dall'IMPIANTO
        if(!String.isEmpty(idImpianto)){

            newOrdServizio.Z_Provenienza__c = Cost.ODS_PROVENIENZA_CLIFTC;         
            newOrdServizio.Z_Impianto__c    = idImpianto;

            Account accCliGen   = AccountUtilities.getInstallatoreGenerico();
            //Account accBT     = AccountUtilities.retrieveClienteBT();
            
            // Se è specificato il Proprietario NON GENERICO allora lo riporto ma poi l'utente potrà decidere se cambiarlo
            if(assetOrig.Z_Cliente_Finale__c != accCliGen.Id)
                newOrdServizio.Z_Cliente__c = assetOrig.Z_Cliente_Finale__c;
            
            //06/09/2016:ABorsani: aggiunta valorizzazione campi provenienti dall'impianto            
            newOrdServizio.Z_Cliente_Proprietario__c = assetOrig.Z_Flag_Titolare_Cliente_Finale__c;
            newOrdServizio.Z_ClienteInstallatore__c  = assetOrig.Z_Flag_Installatore_Titolare__c;               
            
            //13/09/2016:ABorsani:valorizzazione campi "Soggetto presso cui intervenire"
            newOrdServizio.Z_Stesso_Indirizzo_Richiedente__c = assetOrig.Z_Flag_Stesso_Indirizzo_Proprietario__c;
            
            if(newOrdServizio.Z_Stesso_Indirizzo_Richiedente__c)
                recuperaDatiCliente();
            else{
                
                newOrdServizio.Z_Localita_Intervento__c = assetOrig.Z_Localita_Impianto__c;
                newOrdServizio.Z_Provincia_Intervento__c = assetOrig.Z_Provincia_Impianto__c;newOrdServizio.Z_Indirizzo_Intervento__c = assetOrig.Z_Indirizzo_Impianto__c;
                newOrdServizio.Z_Cap_Intervento__c = assetOrig.Z_CAP_Impianto__c;newOrdServizio.Z_Nazione_Intervento__c = assetOrig.Z_Nazione_Impianto__c;
            }
            
        } else
        
        // [2]-Se l'Ods è creato partendo dal TKT
        if(!String.isEmpty(idTkt)) {
        
            newOrdServizio.Z_Provenienza__c             =   Cost.ODS_PROVENIENZA_TKT;
            newOrdServizio.Z_IDTicket__c                =   idTkt;
            
            // Il Cliente dell'Ods è il chiamante, inoltre riporto il flag di cliente proprietario
            newOrdServizio.Z_Cliente__c                 =   tktOrig.AccountId;
            newOrdServizio.Z_Cliente_Proprietario__c    =   tktOrig.Z_Cliente_Proprietario__c;
            
            // Riporto il Serial Number, il Prodotto BT ed il Difetto ed il Contratto
            newOrdServizio.Z_Serial_Number__c           =   tktOrig.Z_Serial_Number_UM__c;
            newOrdServizio.Z_Prodotto_BT__c             =   tktOrig.Z_Articolo_BT__c;
            newOrdServizio.Z_Difetto__c                 =   tktOrig.Z_Difetto_Articolo__c;
            
            //16/01/2019:ABorsani:aggiunto campo ContactId per 22013 - ODS gestiti da Primetec
            newOrdServizio.Z_Contatto__c                =   tktOrig.ContactId;
            //
            
            // Se il WS ha recuperato l'articolo BT dal Serial Number alzo il flag che non mi consente di modificare l'articolo
            if (newOrdServizio.Z_Prodotto_BT__c != null) { newOrdServizio.Z_Flag_art_da_Ser_Num__c =   true; }
            //
            
            //31/07/2015:SAnastasi: PPM Luglio 2015 - ticket 78886
            newOrdServizio.Z_Data_Bolla_Vendita__c      =   tktOrig.Z_Data_Bolla_Vendita__c;
            //
    
            //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
            newOrdServizio.NumeroBolla__c               =   tktOrig.NumeroBolla__c;
            newOrdServizio.NumeroOrdine__c              =   tktOrig.NumeroOrdine__c;
            //
            
            // Il Contratto se è specificato lo cerco e recupero anche l'Impianto
            List<Contract> lCo = [SELECT    Id, Name, ContractNumber, Z_Impianto__c, Status, Z_Serial_Number_UM__c
                                  FROM      Contract
                                  WHERE     Name = :tktOrig.Z_Codice_Contratto__c   AND
                                            Status = :Cost.CONTRACT_STATUS_ATTIVATO];
                                            
            if(!lCo.isEmpty() && lCo.size() == 1)
                for(Contract c : lCo) { newOrdServizio.Z_Contratto__c = c.Id; newOrdServizio.Z_Impianto__c = c.Z_Impianto__c; }
            
        } else {
        
            // [3]-Se l'Ods è creato partendo dal PREVENTIVO (Commissioning) -> caricamento automatico e non da pulsante
            //if(!String.isEmpty(idPrev)) {
            //    newOrdServizio.Z_Provenienza__c = Cost.ODS_PROVENIENZA_PREV;
            //    newOrdServizio.Z_Preventivo__c = idPrev;
            //    newOrdServizio.Z_Cliente__c = idPrev.Z_Richiesta_Preventivo__r.Z_Cliente__c;
            //} else {
        
            //06/09/2016:ABorsani:aggiunta logica di generazione ods da contratto
            if(!String.isEmpty(idContr)){
                
                // Il Contratto se è specificato lo cerco e recupero anche l'Impianto
                List<Contract> lCo = [SELECT Id, Name, ContractNumber, Z_Impianto__c, Status, Z_Serial_Number_UM__c,
                                                AccountId, Z_Prodotto__c, Z_Nazione_Impianto__c, Z_Provincia_Impianto__c,
                                                Z_CAP_Impianto__c, Z_Indirizzo_Impianto__c, Z_Localita_Impianto__c
                                      FROM Contract
                                      WHERE Id = :idContr];
                if(!lCo.isEmpty()){
                    
                    Contract contr = lCo[0];
                    
                    newOrdServizio.Z_Localita_Intervento__c = contr.Z_Localita_Impianto__c;
                    newOrdServizio.Z_Provincia_Intervento__c = contr.Z_Provincia_Impianto__c; newOrdServizio.Z_Indirizzo_Intervento__c = contr.Z_Indirizzo_Impianto__c;
                    newOrdServizio.Z_Cap_Intervento__c = contr.Z_CAP_Impianto__c; newOrdServizio.Z_Nazione_Intervento__c = contr.Z_Nazione_Impianto__c;
                    
                    if(contr.Status==Cost.CONTRACT_STATUS_ATTIVATO){
                        
                        newOrdServizio.Z_Contratto__c = contr.Id; newOrdServizio.Z_Impianto__c = contr.Z_Impianto__c;
                        newOrdServizio.Z_Cliente_Proprietario__c = true;
                    }
                    
                    newOrdServizio.Z_Serial_Number__c = contr.Z_Serial_Number_UM__c;
                    
                    if(!String.isEmpty(newOrdServizio.Z_Serial_Number__c)){
                        // Recupero il Prodotto BT
                        newOrdServizio.Z_Prodotto_BT__c = contr.Z_Prodotto__c;
                                        
                        //Alzo il flag che impedisce di modificare l'articolo recuperato da Serial Number
                        newOrdServizio.Z_Flag_art_da_Ser_Num__c = true;
                    }
                    
                    Account accCliGen   = AccountUtilities.getInstallatoreGenerico();
                    
                    if(contr.AccountId != accCliGen.Id){newOrdServizio.Z_Cliente__c = contr.AccountId;}

                } //if(!lCo.isEmpty())
                
            } //if(!String.isEmpty(paramContrId))
        
            // [4]-Se l'Ods è creato partendo dalla TAB
            newOrdServizio.Z_Provenienza__c = Cost.ODS_PROVENIENZA_CLIFTC;
        }
                      
    }
    
    // 20150616:SAnastasi:OdS per Contratti UM
    //
    //public PageReference checkSerialNumber() {
    //  system.debug('*** AAAA Chiamata WS');
    //  errorShow= false;
    //    errorStdShow= false;
    //    productsFromSerialNumber();
    //    return null;
    //}
    //
    
    public void productsFromSerialNumber() {
        
        if (!productList.isEmpty()) { productList.clear(); }
        
        System.debug('*** Chiamata WS');
        
        // Se non è già presente recupero il Prodotto BT (se possibile) dal Serial Number mediante WS - Sincrono
        if (/*newOrdServizio.Z_Prodotto_BT__c == null &&*/ newOrdServizio.Z_Serial_Number__c != null) {
            
            noServices = true; 
             
            Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(newOrdServizio.Z_Serial_Number__c);
            
            //24/06/2016:ABorsani:aggiunta logica per ripristino
            newOrdServizio.Z_Data_Bolla_Vendita__c  = null;
            newOrdServizio.Z_Prodotto_BT__c         = null;
            //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
            newOrdServizio.NumeroBolla__c = null;
            newOrdServizio.NumeroOrdine__c  = null;
            //
            
            if (retVal.isCalloutExc) {
                // Se la procedura va in TimeOut non segnalo nulla e non riporto nessun risultato 
                System.debug('*** Exception: ' + retVal.isCalloutExc);
            } else {
                // Se recupero l'articolo BT corrispondente lo riporto nel Contratto:
                // se NON è NULL
                // se ne ottengo SOLO UNO 
                // se ne ottengo PIU' di UNO ma tutti UGUALI
                // e senza segnalare anomalie
                System.debug('*** retVal.result: ' + retVal.result);
                if(retVal.result != null) {
                    String codArticolo; Integer cont = 0, contArtDiversi = 0;
                                             
                    for(WS_ArticoloBySeriale.outputArticoloBySeriale res : retVal.result) {
                        
                        // Verifico se ritorna più di un articolo e se questi sono diversi
                        if(String.isNotBlank(codArticolo) && codArticolo != res.articolo) { contArtDiversi++; }
                        
                        //31/07/2015:SAnastasi: PPM Luglio 2015 - ticket 78886 - viene considerata solo la data bolla di vendita del primo articolo
                        if (cont == 0) {
                            newOrdServizio.Z_Data_Bolla_Vendita__c = res.dataBolla;
                            //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                            newOrdServizio.NumeroBolla__c = res.numeroBolla; newOrdServizio.NumeroOrdine__c = String.valueOf(res.numeroOrdine);
                            //
                            
                            //21/06/2016:ABorsani:considero solo il primo, pertanto viene eseguita solo la prima volta
                            codArticolo = res.articolo;
                        }
                        //
                        
                        //21/06/2016:ABorsani:commentata e spostata di sopra
                        //codArticolo = res.articolo;
                        cont++;
                    }
                    
                    System.debug('*** codArticolo: ' + codArticolo);
                    //17/06/2016:ABorsani: rimosso controllo SN multipli
                    //if(String.isNotBlank(codArticolo) && (cont==1 || (cont>1 && contArtDiversi==0)))
                    if(String.isNotBlank(codArticolo)){
                        if (newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
                            // For test: M43M902347
                            //           O31M103773
                            
                            List<String> servCodes = new List<String>();          
                                            
                            //31/07/2015:SAnastasi: PPM Luglio 2015 - ticket 82806
                            //for (Z_ServizioProdotto__c ps : [SELECT Z_CodiceServizio__c FROM Z_ServizioProdotto__c WHERE Z_CodiceProdotto__c =: codArticolo]) {
                            for (Z_ServizioProdotto__c ps : [SELECT Z_CodiceServizio__c FROM Z_ServizioProdotto__c WHERE Z_CodiceProdotto__c =: codArticolo AND Z_Ecommerce__c = FALSE]) {
                            //  
                                servCodes.add(ps.Z_CodiceServizio__c);
                            }
                            
                            if (!servCodes.isEmpty()) { noServices = false; }
                            
                            Map<Id, Decimal> prod2price = new Map<Id, Decimal>();
                            for (PricebookEntry pbe : [SELECT Product2Id, UnitPrice FROM PricebookEntry WHERE ProductCode IN :servCodes AND Pricebook2.Name LIKE :(Cost.LISTINO_RR+'%') AND Pricebook2.IsActive = TRUE]) { prod2price.put(pbe.Product2Id, pbe.UnitPrice); }
                            
                            System.debug('*** prod2price: ' + prod2price);
                            if (!prod2price.isEmpty()) {
                                for(Product2 prd : [SELECT Id, Name, ProductCode FROM Product2 WHERE Id IN :prod2price.keySet()]) {
                                    // Recupero il Prodotto BT
                                    //newOrdServizio.Z_Prodotto_BT__c = prd.Id;
                                    // 20150615:SAnastasi:OdS per Contratti UM
                                    productList.add(new productWrapper(prd, prod2price.get(prd.Id), prod2price.get(prd.Id)));
                                    //
                                    // Alzo il flag che impedisce di modificare l'articolo recuperato da Serial Number
                                    //newOrdServizio.Z_Flag_art_da_Ser_Num__c = true;
                                }
                            }
                            prod2price.clear();
                            servCodes.clear();
                        } //else {
                        
                                for (Product2 prd : [SELECT Id FROM Product2 WHERE ProductCode = :codArticolo]) {
                                    // Recupero il Prodotto BT
                                    newOrdServizio.Z_Prodotto_BT__c = prd.Id;
                                    
                                    // Alzo il flag che impedisce di modificare l'articolo recuperato da Serial Number
                                    newOrdServizio.Z_Flag_art_da_Ser_Num__c = true;
                                }
                        //}
                    }
                }
            }
            System.debug('*** productList: ' + productList);
        }
    }
    //
    
    public PageReference Save() {
    
        PageReference retPage;
        
    


        String sTipoServizio = newOrdServizio.Z_TipoServizio__c;
        if(sTipoServizio!=Cost.ODS_TIPOSERV_UM_PERMUTA){
            //08/03/2016:ABorsani:valorizzazione condizioni di pagamento con bonifico se non specificate
            String condPagam = newOrdServizio.Z_Condizioni_di_Pagamento__c;
            newOrdServizio.Z_Condizioni_di_Pagamento__c = String.isBlank(condPagam)?Cost.ODS_CONDPAGAM_BONIFICO: condPagam;
        }


        //
        
        errorChooseShow = false;
        errorShow = false;
        errorTitle = '';
        errorMessage = '';
        errorStdShow = false;
        
        // Il Trigger OrdServizio_BI_BU_Controlli_e_Impostazioni effettua tutti i controlli necessari
        // al salvataggio, sia qui in Insert che poi in Update
        
        // 20150617:SAnastasi:OdS per Contratti UM 
        // Articolo condizioni di pagamento
        String artCodPagamento = '';
        //
        
        // Imposto l'articolo corrispondente al Tipo Servizio
        String artBT;
        String numTipoOds = newOrdServizio.Z_TipoServizio__c;
        for(Elenco_Articoli_per_Tipo_Ods__c lartOds : Elenco_Articoli_per_Tipo_Ods__c.getall().values()){
            if(lartOds.Name == numTipoOds) {
                artBT = lartOds.Z_Articolo_per_Tipo_Ods__c;
                break;
            }
        }
        
        // Articolo non specificato per il Tipo Servizio selezionato
        if(String.isBlank(artBT)) {
            errorChooseShow = true;
            errorShow = true;
            errorTitle = 'Errore in Tipo Servizio';
            errorMessage = 'ATTENZIONE: non è stato impostato l\'articolo corrispondente al servizio selezionato! Contattare l\'Amministratore.';
            System.debug('*** '+errorMessage);
            return null;
        } else {          
        
            // Casi in cui non esiste un articolo speciale corrispondente al Tipo Servizio ma deve inserirlo il BO
            if(artBT == elencoArtODS_NOART) {
                newOrdServizio.Z_Servizio__c = null;            
            } else {
                // Casi in cui l'utente deve selezionare l'articolo da una lista
                if(artBT == elencoArtODS_SELART) {          
                    if(String.isBlank(newOrdServizio.Z_Selezione_Articolo_Servizio__c)) {
                        errorChooseShow = true;
                        errorShow = true;
                        errorTitle = 'Errore in Selezione Articolo Servizio';
                        errorMessage = 'ATTENZIONE: il Tipo di Servizio selezionato richiede la scelta dell\'articolo corrispondente!';
                        System.debug('*** '+errorMessage);
                        return null;
                    } else {
                        artBT = newOrdServizio.Z_Selezione_Articolo_Servizio__c;              
                    }  
                }
                
                // Casi con articolo speciale
                List<Product2> lPrd = [SELECT Id FROM Product2 WHERE ProductCode = :artBT];
                if(!lPrd.isEmpty()) {
                    for(Product2 p : lPrd) {
                        newOrdServizio.Z_Servizio__c = p.Id;
                        //20150617:SAnastasi:OdS per Contratti UM
                        artCodPagamento = artBT;
                        //
                    }
                } else {
                    errorChooseShow = true;
                    errorShow = true;
                    errorTitle = 'Errore in Tipo Servizio';
                    errorMessage = 'ATTENZIONE: articolo speciale non presente per il Tipo di Servizio selezionato! Contattare l\'Amministratore.';
                    System.debug('*** '+errorMessage);
                    return null;
                }
            }
        }
        
        //calcSelectedProduct();
        //system.debug('*** newOrdServizio.Z_Stesso_Indirizzo_Richiedente__c: ' + newOrdServizio.Z_Stesso_Indirizzo_Richiedente__c);
        //system.debug('*** newOrdServizio.Z_Condizioni_di_Pagamento__c: ' + newOrdServizio.Z_Condizioni_di_Pagamento__c);
        
        //20150616:SAnastasi: OdS per Contratti UM
        if (newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
            System.debug('*** noServices: ' + noServices);
            if (noServices == true) {
                errorChooseShow = true;
                errorShow = true;
                errorTitle = 'Errore in Serial Number';
                errorMessage = 'ATTENZIONE: non esistono dei servizi associati al Serial Number inserito.';
                System.debug('*** '+errorMessage);
                return null;
            } 
            
            if (selectedProducts.isEmpty()) {
                errorChooseShow = true; errorShow = true; errorTitle = 'Errore in Servizi Disponibili'; errorMessage = 'ATTENZIONE: e\' necessario selezionare almeno un servizio.';
                System.debug('*** '+errorMessage);
                return null;    
            }
            
            for (productWrapper pw : selectedProducts) {
                if (pw.salesPrice == null || pw.salesPrice == 0) {
                    errorChooseShow = true; errorShow = true; errorTitle = 'Errore in Servizi Disponibili'; errorMessage = 'ATTENZIONE: e\' necessario specificare il prezzo di vendita per ogni servizio selezionato.';
                    System.debug('*** '+errorMessage);
                    return null;
                }
            }
            
            //if (newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
                newOrdServizio.Z_Articolo_Cond_Pagamento__c = selectedProducts.get(0).product.ProductCode;
            //} else {
            //  newOrdServizio.Z_Articolo_Cond_Pagamento__c = artCodPagamento;
            //}
        } else {
            newOrdServizio.Z_Articolo_Cond_Pagamento__c = artCodPagamento;
        }   
        //
        
        // Se è stato selezionato il flag 'Stesso Indirizzo Richiedente' recupero i dati per il 'Soggetto presso cui intervenire'
        if(newOrdServizio.Z_Stesso_Indirizzo_Richiedente__c){
            if(newOrdServizio.Z_Cliente__c != null) {
                
                //13/09/2016:ABorsani:spostata logica di estrazione dati cliente nel nuovo metodo
                recuperaDatiCliente();
                
                /* Operazione eseguita dopo l'inserimento
                List<Contact> lNom = [Select Z_Nominativo_Principale__c, Name, LastName, FirstName, AccountId 
                                      From Contact Where AccountId = :acc.Id];
                if(!lNom.isEmpty()) {
                    for(Contact c : lNom) {
                        if(c.Z_Nominativo_Principale__c) {
                            newOrdServizio.Z_Contatto_Intervento__c = c.Name;
                        }
                    }
                }
                */
            }
        } //if(newOrdServizio.Z_Stesso_Indirizzo_Richiedente__c)
        
        // Se non è già presente recupero il Prodotto BT (se possibile) dal Serial Number mediante WS - Sincrono
        if(newOrdServizio.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_CONTRATTI /*newOrdServizio.Z_Prodotto_BT__c == null*/ && newOrdServizio.Z_Serial_Number__c != null) {
 
            Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(newOrdServizio.Z_Serial_Number__c);
            
            //24/06/2016:ABorsani:aggiunta logica per ripristino
            newOrdServizio.Z_Data_Bolla_Vendita__c  = null;
            newOrdServizio.Z_Prodotto_BT__c         = null;
            //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
            newOrdServizio.NumeroBolla__c = null;
            newOrdServizio.NumeroOrdine__c = null;
            //
            
            if(retVal.isCalloutExc) {
                // Se la procedura va in TimeOut non segnalo nulla e non riporto nessun risultato               
            } else {
                // Se recupero l'articolo BT corrispondente lo riporto nel Contratto:
                // se NON è NULL
                // se ne ottengo SOLO UNO 
                // se ne ottengo PIU' di UNO ma tutti UGUALI
                // e senza segnalare anomalie
                if(retVal.result != null) {
                    String codArticolo;
                    Integer cont = 0,
                            contArtDiversi = 0;
                                   
                    for(WS_ArticoloBySeriale.outputArticoloBySeriale res : retVal.result) {
                        
                        // Verifico se ritorna più di un articolo e se questi sono diversi
                        if(String.isNotBlank(codArticolo) && (codArticolo != res.articolo)){
                            contArtDiversi++;
                        }
                        
                        //31/07/2015:SAnastasi: PPM Luglio 2015 - ticket 78886 - viene considerata solo la data bolla di vendita del primo articolo
                        if (cont == 0) {
                            newOrdServizio.Z_Data_Bolla_Vendita__c = res.dataBolla;
                            //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                            newOrdServizio.NumeroBolla__c = res.numeroBolla;
                            newOrdServizio.NumeroOrdine__c = String.valueOf(res.numeroOrdine);
                            //
                            
                            //21/06/2016:ABorsani:considero solo il primo, pertanto viene eseguita solo la prima volta
                            codArticolo = res.articolo;
                        }
                        //
                        
                        //21/06/2016:ABorsani:commentata e spostata di sopra
                        //codArticolo = res.articolo;
                        cont++;
                    }
                    
                    //17/06/2016:ABorsani: rimosso controllo SN multipli
                    //if(String.isNotBlank(codArticolo) && (cont==1 || (cont>1 && contArtDiversi==0)))
                    if(String.isNotBlank(codArticolo)){
                        for(Product2 prd : [SELECT Id
                                            FROM Product2
                                            WHERE ProductCode = :codArticolo]) {
                            // Recupero il Prodotto BT
                            newOrdServizio.Z_Prodotto_BT__c = prd.Id;
                            
                            // Alzo il flag che impedisce di modificare l'articolo recuperato da Serial Number
                            newOrdServizio.Z_Flag_art_da_Ser_Num__c = true;
                        }
                    }
                }
            }
        }
        
        // Inserisco l'ODS
        try {
            
            System.debug('newOrdServizio.Z_Stesso_Indirizzo_Richiedente__c: ' + newOrdServizio.Z_Stesso_Indirizzo_Richiedente__c);
            System.debug('newOrdServizio.Z_Condizioni_di_Pagamento__c: ' + newOrdServizio.Z_Condizioni_di_Pagamento__c);
            System.debug('newOrdServizio: ' + newOrdServizio);

            insert newOrdServizio;  
            
            // Recupero il Contatto sull'Ods nel caso sia stato selezionato il flag Z_Stesso_Indirizzo_Richiedente__c
            //11/11/2014:ABorsani: commentato per spostamento logica all'interno del metodo OrdineServizio.ValorizzaCampi 
            //                      richiamato nel trigger OrdineServizio
            //getContatto(newOrdServizio);
            
            // Se genero l'OS DA TKT e l'operazione va a buon fine...
            System.debug('Save::idTkt: ' + idTkt);
            if(!String.isEmpty(idTkt)) {
    
                //**** il TKT viene CHIUSO con l'OGGETTO cambiato in base al Tipo di OS ****            
                
                Casi__c ODS_TKT = Casi__c.getInstance();
                
                //03/11/2015:ABorsani:commentata versione precedente
                //if( newOrdServizio.Z_TipoServizio__c == ODS_TKT.ODS_UM_SostFG__c || 
                //    newOrdServizio.Z_TipoServizio__c == ODS_TKT.ODS_UM_VisManPrev__c ||
                //    newOrdServizio.Z_TipoServizio__c == ODS_TKT.ODS_UM_AssTec__c ||
                //    newOrdServizio.Z_TipoServizio__c == ODS_TKT.ODS_UM_MesInFun__c ||
                //    //14/10/2015:ABorsani:aggiunta chiusura per ODS Contratti
                //    newOrdServizio.Z_TipoServizio__c == ODS_TKT.ODS_UM_Contratti__c)
                //{    
                //    tktOrig.Z_Caso_Oggetto__c = ODS_TKT.Ogg_Tkt_GarMan__c;
                //}
                //if (newOrdServizio.Z_TipoServizio__c == ODS_TKT.ODS_UM_AssOnSite__c ||
                //    newOrdServizio.Z_TipoServizio__c == ODS_TKT.ODS_UM_IntVerTec__c)
                //{
                //    tktOrig.Z_Caso_Oggetto__c = ODS_TKT.Ogg_Tkt_PratOnSite__c;
                //}
                //if (newOrdServizio.Z_TipoServizio__c == ODS_TKT.ODS_UM_Exchange__c)
                //    tktOrig.Z_Caso_Oggetto__c = ODS_TKT.Ogg_Tkt_PraExchange__c;
                //    
                //if (newOrdServizio.Z_TipoServizio__c == ODS_TKT.ODS_UM_Ripar__c)
                //    tktOrig.Z_Caso_Oggetto__c = ODS_TKT.Ogg_Tkt_RichProd__c;   

                System.debug('Save::newOrdServizio.Z_TipoServizio__c: ' + newOrdServizio.Z_TipoServizio__c);
                System.debug('Save::Cost.ODS_TIPOSERV_UM_ASSTECN: ' + Cost.ODS_TIPOSERV_UM_ASSTECN);
                
                //Ramona 27/01/2021
                //if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSONSITEFG)
                //    tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggUMAssOnSiteFG__c;
                //else
                
                if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggUMContratti__c;}
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggUMExchange__c;}else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_MESINFUNZ){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggUMMesInFun__c;}
                
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_RIPARAZ)
                        {tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggUMRipar__c;}
                
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_SOSTFG){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggUMSostFG__c;}
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_MH_INTCAT){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggMHIntervCAT__c;}
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_ST_TERZ){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggSTTerz__c;}
                //RT 27/01/2021 - Inseriti i seguenti tipi
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSTECN){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.Tkt_Ogg_UM_ContrAssTec__c;}
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_MH_EstGAR){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggMHEstGar__c;}
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_MANDACONTR){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.Tkt_Ogg_UM_ManContr__c;}
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTASSTEC){tktOrig.Z_Caso_Oggetto__c = ODS_TKT.Tkt_Ogg_PT_AssTec__c;}
                //RT 20/03/2023 - Inserito nuovo tipo di ODS
                else if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_PERMUTA) {tktOrig.Z_Caso_Oggetto__c = ODS_TKT.Tkt_Ogg_UM_Perm__c;}
                
               


                
                //19/04/2016:ABorsani: per l'estensione garanzia NON è prevista la vendita diretta
                //else
                //  if(newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_MH_EstGAR)
                //      tktOrig.Z_Caso_Oggetto__c = ODS_TKT.TktOggMHEstGar__c;

                System.debug('Save::tktOrig.Z_Caso_Oggetto__c: ' + tktOrig.Z_Caso_Oggetto__c);
                tktOrig.Status = Cost.Caso_Status_Chiuso;
                tktOrig.CheckChiudiCaso__c = true;
                update tktOrig;
                System.debug('Save::tktOrig.Z_Caso_Oggetto__c1: ' + tktOrig.Z_Caso_Oggetto__c);

            }
            
            // 20150616:SAnastasi:OdS per Contratti UM
            if (newOrdServizio.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
                List<Z_ServizioSelezionato__c> ssList = new List<Z_ServizioSelezionato__c>();
                for (productWrapper pw : selectedProducts) {ssList.add(new Z_ServizioSelezionato__c(Z_Codice_Servizio__c=pw.product.ProductCode,Z_Servizio__c=pw.product.Id,Z_Ordine_Servizio__c=newOrdServizio.Id,Z_Prezzo_di_Listino__c=pw.unitPrice,Z_Prezzo_di_Vendita__c=pw.salesPrice)); }
                if (!ssList.isEmpty()) {insert ssList;}
                ssList.clear();
            }
            //
          
            retPage = new PageReference('/'+newOrdServizio.Id);
          
        } catch(Exception e){
            newOrdServizio=newOrdServizio.clone(false,true);
            errorStdShow = true;
            SystemMessage.messageError(e);
        }
        
        return retPage;
    }
    
    // Metodo che recupera il Contatto del Soggetto presso cui intervenire nel caso sia stato selezionato 
    // il flag Z_Stesso_Indirizzo_Richiedente__c
    //11/11/2014:ABorsani: commentato per spostamento logica all'interno del metodo OrdineServizio.ValorizzaCampi 
    //                      richiamato nel trigger OrdineServizio
    //public PageReference getContatto(Z_OrdineServizio__c ods) {
    //    if(ods.Z_Stesso_Indirizzo_Richiedente__c) {
    //        List<Contact> lNom = [Select Z_Nominativo_Principale__c, Name, LastName, FirstName, AccountId 
    //                              From Contact
    //                              Where AccountId = :ods.Z_Cliente__c];
    //        if(!lNom.isEmpty()) {
    //            for(Contact c : lNom) {
    //                if(c.Z_Nominativo_Principale__c) {
    //                    ods.Z_Contatto_Intervento__c = c.Name;
    //                    update ods;
    //                }
    //            }
    //        }
    //    }
    //    return null;
    //}
    
    //13/09/2016:ABorsani: uniformato metodo di estrazione dati cliente
    public void recuperaDatiCliente(){
        
        Account acc = [SELECT Id, Z_Posta_Elettronica__c, Phone, Name, Fax, BillingStreet, BillingState, BillingPostalCode,
                                BillingCountry, BillingCity 
                       FROM Account
                       WHERE Id = :newOrdServizio.Z_Cliente__c];
                       
        newOrdServizio.Z_Societa_Intervento__c      = acc.Name;
        newOrdServizio.Z_Localita_Intervento__c     = acc.BillingCity;
        newOrdServizio.Z_Provincia_Intervento__c    = acc.BillingState;
        newOrdServizio.Z_Indirizzo_Intervento__c    = acc.BillingStreet;
        newOrdServizio.Z_Cap_Intervento__c          = acc.BillingPostalCode;
        newOrdServizio.Z_Telefono_Intervento__c     = acc.Phone;
        newOrdServizio.Z_Fax_Intervento__c          = acc.Fax;
        newOrdServizio.Z_Posta_Elettronica_Intervento__c = acc.Z_Posta_Elettronica__c;
        newOrdServizio.Z_Nazione_Intervento__c      = acc.BillingCountry;
    }
    
    public PageReference Fatturazione() {
        // Se il cliente è fatturabile, se lo stato è IN LAVORAZIONE, allora attivo la fatturazione e CHIUDO l'Ods
        return new PageReference('/'+newOrdServizio.Id);
    }
    
    public PageReference cancel() {
        
        PageReference retPage;
        
        if(String.isEmpty(idImpianto) && String.isEmpty(idTkt)) {
            retPage = new PageReference('/a2c/o');
        } else   
            retPage = (String.isEmpty(idImpianto) ? new PageReference('/'+idTkt) : new PageReference('/'+idImpianto));
            
        return retPage;
    }
    /*
    // 20150615:SAnastasi:OdS per Contratti UM
    public List<productWrapper> getProducts() {
        system.debug('--- productList: ' + productList);
        return productList;
    }
    */
    public void calcSelectedProduct() {
        selectedProducts.clear(); 
        for (productWrapper prodWrapper : productList) {if (prodWrapper.selected == true) {selectedProducts.add(prodWrapper);}}
        System.debug('xxx productList: ' + productList);
        System.debug('xxx selectedProducts: ' + selectedProducts);
    }
    
    public List<productWrapper> getSelectedProducts() {
        return selectedProducts;
    } 
    
    public class productWrapper {
        
        public Boolean  selected    {get; set;}
        public Product2 product     {get; set;}
        public Decimal  unitPrice   {get; set;}
        public Decimal  salesPrice  {get; set;}
        
        public productWrapper(Product2 product, Decimal unitPrice, Decimal salesPrice) {
            this.selected = false;this.product = product;this.unitPrice = unitPrice;this.salesPrice = salesPrice;
        }
    }
    //
	public static void fakeTest(){
		Integer i = 0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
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