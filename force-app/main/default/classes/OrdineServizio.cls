/**
*   Autore:         Andrea Borsani
*   Data creazione: 06/11/2014
*   Descrizione:    Classe che contiene i metodi inovcati dal trigger omonimo
*
**/
public class OrdineServizio {

    //16/02/2016:ABorsani: aggiunta per fatturare 1 sola volta
    public static boolean runRichiestaFatt = false;

    //Valorizza i campi richiesti
    public static void ValorizzaCampi(List<Z_OrdineServizio__c> listNew, Map<Id,Z_OrdineServizio__c> mapOld){
        
        Set<String> setSerialNumber = new Set<String>();
        List<Z_OrdineServizio__c> listODSerNum = new List<Z_OrdineServizio__c>();
        
        //RScarcali 20160127 - Richiesta Margherita --> non è più necessario popolare il campo Z_Contatto_Intervento__c automaticamente     
        //Map<Id, List<Z_OrdineServizio__c>> mapStessoIndRich = new Map<Id, List<Z_OrdineServizio__c>>();
        //
        boolean isInsert = (mapOld==null);
        
        //22/03/2016:ABorsani:valorizzazione campi account
        Map<Id, List<Z_OrdineServizio__c>> mapAccODS = new Map<Id, List<Z_OrdineServizio__c>>();
        
        for(Z_OrdineServizio__c ods: listNew){
            
            //11/04/2016:Aborsani:commentato
            //ods.Z_ClienteGenericoNonFatturabile__c = false; // R.S. 20160201 Task 80634
            
            /* RScarcali 20160127 - Richiesta Margherita --> non è più necessario popolare il campo Z_Contatto_Intervento__c automaticamente
            //Valorizzazione Contatto Principale
            if(ods.Z_Stesso_Indirizzo_Richiedente__c && ods.Z_Cliente__c!=null && 
                    (isInsert || mapOld.get(ods.Id).Z_Stesso_Indirizzo_Richiedente__c!=ods.Z_Stesso_Indirizzo_Richiedente__c)){
                
                if(!mapStessoIndRich.containsKey(ods.Z_Cliente__c))
                    mapStessoIndRich.put(ods.Z_Cliente__c, new List<Z_OrdineServizio__c>{ods});
                else
                    mapStessoIndRich.get(ods.Z_Cliente__c).add(ods);
            }
            */
            
            //Recupera il riferimento al contratto attivo e al suo impianto se il serial number 
            //risulta cambiato e valorizzato
            if(((isInsert && ods.Z_Provenienza__c!=Cost.ODS_PROVENIENZA_eCOMM) || (!isInsert && mapOld.get(ods.Id).Z_Serial_Number__c!=ods.Z_Serial_Number__c))){
                
                if(ods.Z_Serial_Number__c!=null)
                    setSerialNumber.add(ods.Z_Serial_Number__c.toUppercase());
                
                listODSerNum.add(ods);
            }
            
            //Imposto il cliente di fatturazione uguale al richiedente
            if(ods.Z_StessoClienteRichFatt__c)
                ods.Z_ClienteFatturazione__c = ods.Z_Cliente__c;
                
            //22/03/2016:ABorsani:valorizzazione campi account
            if(ods.Z_Cliente__c!=null && 
                    (isInsert || mapOld.get(ods.Id).Z_Cliente__c!=ods.Z_Cliente__c)){
                
                if(!mapAccODS.containsKey(ods.Z_Cliente__c))
                    mapAccODS.put(ods.Z_Cliente__c, new List<Z_OrdineServizio__c>{ods});
                else
                    mapAccODS.get(ods.Z_Cliente__c).add(ods);
            }
            
                   
            if(!isInsert &&
                (ods.Stato__c == Cost.ODS_PREVENTIVATO && ods.Z_Scheda_Ricevuta__c && !mapOld.get(ods.Id).Z_Scheda_Ricevuta__c) //||
                    //20/05/2015:ABorsani: aggiunto legame con l'impianto anche per gli ODS Keort (associazione a prodotto LG-V/INSTMODP o LG-V/INSTCONVP)
                    //22/04/20116:ABorsani:commentato per consentire selezione impianto
                    //(ods.Stato__c==Cost.ODS_BOZZA && ods.Z_TipoServizio__c==Cost.ODS_TIPOSERV_UM_MESINFUNZ &&
                    //(ods.Z_Selezione_Articolo_Servizio__c == Cost.ODS_KEORT_ART1 || ods.Z_Selezione_Articolo_Servizio__c == Cost.ODS_KEORT_ART2)
                    //)
            )
                // Passo lo stato in REGISTRATO
                ods.Stato__c = Cost.ODS_REGISTRATO;
        }
        
        // RScarcali 20160127 - Richiesta Margherita --> non è più necessario popolare il campo Z_Contatto_Intervento__c automaticamente
        //if(!mapStessoIndRich.isEmpty()){
        //  
        //  //Estrazione nominativo principale per i soggetti coincidenti col richiedente
        //  for(Contact nomPrinc: [Select Z_Nominativo_Principale__c, Name, LastName, FirstName, AccountId 
        //                              From Contact 
        //                              Where AccountId = :mapStessoIndRich.keySet() and Z_Nominativo_Principale__c=true])
        //      for(Z_OrdineServizio__c ods: mapStessoIndRich.get(nomPrinc.AccountId))
        //          ods.Z_Contatto_Intervento__c = nomPrinc.Name;
        //}
        //
        if(!mapAccODS.isEmpty()){
            
            for(Account acc: [Select Id, Phone, Fax, Z_Posta_Elettronica__c, BillingStreet, 
                                    BillingCity, BillingCountry, BillingPostalCode, BillingState
                               From Account
                               Where Id in :mapAccODS.keySet()])
                for(Z_OrdineServizio__c ods: mapAccODS.get(acc.Id)){
                    
                    ods.Z_Indirizzo_Cliente__c          = acc.BillingStreet;
                    ods.Z_Localita_Cliente__c           = acc.BillingCity;
                    ods.Z_Cap_Cliente__c                = acc.BillingPostalCode;
                    ods.Z_Provincia_Cliente__c          = acc.BillingState;
                    ods.Z_Fax_Cliente__c                = acc.Fax;
                    ods.Z_Telefono_Cliente__c           = acc.Phone;
                    ods.Z_Posta_Elettronica_Cliente__c  = acc.Z_Posta_Elettronica__c;
                }
        }

        Util_ODS.RecuperaContrattoImpiantoSerialNumber(setSerialNumber, listODSerNum);
    }
    
    //29/03/2016:ABorsani:generazione impianti
    public static void generaImpianto(List<Z_OrdineServizio__c> listNew, Map<Id,Z_OrdineServizio__c> mapOld){
        
        //29/03/2016:ABorsani:gestione ODS impianto
        Map<Id, List<Z_OrdineServizio__c>> mapAccImpODS = new Map<Id, List<Z_OrdineServizio__c>>();
        
        boolean isInsert = (mapOld==null);
        
        for(Z_OrdineServizio__c ods: listNew)
            //Verifico se l'ods non abbia un impianto, affinché si determini la sua generazione
            if(ods.Z_Impianto__c == null && ods.Stato__c == Cost.ODS_REGISTRATO && 
                        (isInsert || (!isInsert && ods.Stato__c!=mapOld.get(ods.Id).Stato__c))){
                
                if(!mapAccImpODS.containsKey(ods.Z_Cliente__c))
                    mapAccImpODS.put(ods.Z_Cliente__c, new List<Z_OrdineServizio__c>{ods});
                else
                    mapAccImpODS.get(ods.Z_Cliente__c).add(ods);
            }
        
        if(!mapAccImpODS.isEmpty()){
            
            Map<Id, List<Asset>> mapAccAsset = new Map<Id, List<Asset>>();
            
            //Raggruppo gli impianti dei clienti
            for(Asset imp: [select Z_Cliente_Finale__c, id
                            from Asset
                            where Z_Cliente_Finale__c in :mapAccImpODS.keyset()
                            ])
                if(!mapAccAsset.containsKey(imp.Z_Cliente_Finale__c))
                    mapAccAsset.put(imp.Z_Cliente_Finale__c, new List<Asset>{imp});
                else
                    mapAccAsset.get(imp.Z_Cliente_Finale__c).add(imp);
            
            //Lista che conterrà gli ODS su cui generare l'impianto
            List<Z_OrdineServizio__c> listODSNoImp = new List<Z_OrdineServizio__c>();
            Asset imp;
            
            for(Id accId: mapAccImpODS.keySet()){
                
                //Nessun impianto trovato per il cliente
                if(!mapAccAsset.containsKey(accId))
                    listODSNoImp.addAll(mapAccImpODS.get(accId));
                else
                    //Esiste un solo impianto--> lo associo all'ODS
                    if(mapAccAsset.get(accId).size()==1){
                        
                        imp = mapAccAsset.get(accId)[0];
                        
                        for(Z_OrdineServizio__c ods: mapAccImpODS.get(accId))
                            ods.Z_Impianto__c = imp.Id;
                    }else{
                        
                        //Esiste almeno un impianto per il cliente ODS--> da associare tramite pulsante
                    }   
            }
            
            if(!listODSNoImp.isEmpty())
                //Generazione impianto
                Util_ODS.GeneraImpianto(listODSNoImp, null);
        } //if(!mapAccImpODS.isEmpty())
    }
    
    // 20/10/2015 -RB: recupera valori da WS e popola (o cancella) relativi campi (on after update/insert)
    public static Boolean executingCallout = false;

    public static void checkClienteFatt(List<Z_OrdineServizio__c> listNew, Map<Id, Z_OrdineServizio__c> mapOld){
        
        if (!OrdineServizio.executingCallout) {
            
            List<Z_OrdineServizio__c> odsList = new List<Z_OrdineServizio__c>();
            List<Id> clientIds = new List<Id>();
            
            //12/02/2016:ABorsani:il ws viene escluso per l'ecommerce
            //08/04/2016:ABorsani:rimosso vincolo eCommerce per fatturazione cliente generico
            for (Z_OrdineServizio__c ods: listNew) {
                if (//ods.Z_Provenienza__c!=Cost.ODS_PROVENIENZA_eCOMM &&
                    ( 
                        (Trigger.isInsert && !String.isBlank(ods.Z_Cliente__c)) ||
                        (Trigger.isUpdate && !String.isBlank(ods.Z_Cliente__c) && ods.Z_Cliente__c != mapOld.get(ods.Id).Z_Cliente__c))
                    ){
                    
                    odsList.add(ods); 
                    clientIds.add(ods.Z_Cliente__c);
                } 
            }
            
            System.debug('-RB: odsList= ' + odsList);
            System.debug('-RB: clientIds= ' + clientIDs);
            
            if (!odsList.isEmpty()) {
                
                OrdineServizio.executingCallout = true;
                
                String serializedOdsList = JSON.serialize(odsList);
                String serializedClientIds = JSON.serialize(clientIds);

                //if(!Util_ODS.stopWsCodFatt)
                //EScudo, 07/11/2018, added to avoid error from future and batches
                if(!System.isBatch() && !System.isFuture())
                    valorizzaCodiciFatturazione(serializedOdsList, serializedClientIds);
            }
        }
    }

    @future(callout=true)
    public static void valorizzaCodiciFatturazione(String serializedOdsList, String serializedClientIds) {
        
        List<Z_OrdineServizio__c> odsList = (List<Z_OrdineServizio__c>)JSON.deserialize(serializedOdsList, List<Z_OrdineServizio__c>.class);
        List<Id> clientIds = (List<Id>)JSON.deserialize(serializedClientIds, List<Id>.class);
        
        Map<Id,Z_OrdineServizio__c> mapOrigODS = new Map<Id,Z_OrdineServizio__c>(odsList);
        
        Map<Id, Z_OrdineServizio__c> modifiedOdsMap = new Map<Id, Z_OrdineServizio__c>();
        for (Z_OrdineServizio__c o: odsList) {
            modifiedOdsMap.put(o.Id, new Z_OrdineServizio__c(Id=o.Id));
        }
        
        List<Account> clientList = [SELECT Z_IDCliente__c, Z_Stato_Fatt__c
                                    FROM Account
                                    WHERE Id IN :clientIds];
        
        Map<Id, Account> clientMap = new Map<Id, Account>(clientList);
        
        WS_CondizioniCliente.CondizioniClientePort ws = new WS_CondizioniCliente.CondizioniClientePort();
        WS_CondizioniCliente.outputCondizioniCliente[] destinations;
        
        List<Z_CodiceFatturazione__c> nuoviCodiciFatt = new List<Z_CodiceFatturazione__c>();
        List<Z_CodiceFatturazione__c> codiciFattCurr;
        String nomeCf;
        Set<String> inserted = new Set<String>();
        integer numRes;
        
        Utility__c utCS = Utility__c.getInstance();
        
        List<Id> odsIds = new List<Id>();
        for (Z_OrdineServizio__c ods: odsList) {
            odsIds.add(ods.Id);
            
            if (clientMap.get(ods.Z_Cliente__c).Z_Stato_Fatt__c) { // cliente non fatturabile
                modifiedOdsMap.get(ods.Id).Z_CodiceFatturazione__c = mapOrigODS.get(ods.Id).Z_Provenienza__c!=Cost.ODS_PROVENIENZA_eCOMM? 
                                                                            utCS.Z_Cliente_Fatturazione_Generico__c: utCS.Z_CliFattGenEcomm__c;
                modifiedOdsMap.get(ods.Id).Z_Condizioni_di_Pagamento__c = 'Bonifico anticipato';
            } else { // cliente fatturabile

                if(!Test.isRunningTest())
                    destinations = ws.getCondAnagCliente(
                        Integer.valueOf(clientMap.get(ods.Z_Cliente__c).Z_IDCliente__c.substringBefore('-')), 
                        Integer.valueOf(clientMap.get(ods.Z_Cliente__c).Z_IDCliente__c.substringAfter('-')),
                        ods.Z_Articolo_Cond_Pagamento__c
                    );
                else{
                    
                    WS_CondizioniCliente.outputCondizioniCliente occ = new WS_CondizioniCliente.outputCondizioniCliente();
                    occ.codiceCliente   = 1234;
                    occ.codiceSede      = 1;
                    
                    destinations = new List<WS_CondizioniCliente.outputCondizioniCliente>{occ};
                }
                
                System.debug('-RB: destinations= ' + destinations);
                    
                codiciFattCurr = new List<Z_CodiceFatturazione__c>();
                
                for (WS_CondizioniCliente.outputCondizioniCliente dest: destinations) {

                    if (dest.codiceCliente != 0) {
                        nomeCf = ods.Name + '.' + dest.codiceCliente + '-' + dest.codiceSede;
                        if (!inserted.contains(nomeCf)) {
                            codiciFattCurr.add(
                                new Z_CodiceFatturazione__c(
                                    Z_OrdineServizio__c = ods.Id,
                                    Name = nomeCf,
                                    Z_CodiceDestinazione__c     = '' + dest.codiceCliente + ('-' + ('' + dest.codiceSede).leftPad(3)).replace(' ', '0'),
                                    Z_CondizionePagamento__c    = '' + dest.condPagamento,
                                    Z_DescrizioneCondizionePagamento__c = (dest.descrPagamento != null ? dest.descrPagamento : '' + dest.condPagamento),
                                    Z_AltraDestinazione__c      = dest.altraDestCondizioni == 0 ? null : 
                                                                        dest.altraDestCondizioni + ('-' + ('' + dest.codiceSede).leftPad(3)).replace(' ', '0'),
                                    Z_ScontoCassa__c = dest.scCassa
                                ));
                            inserted.add(nomeCf);
                        }
                    }
                }
                
                numRes = codiciFattCurr.size();
                if (numRes == 1) {
                    
                    //La chiamata al WS ha restituito un solo risultato
                    codiciFattCurr[0].Z_Selezionato__c = true;
                    modifiedOdsMap.get(ods.Id).Z_CodiceFatturazione__c = codiciFattCurr[0].Z_CodiceDestinazione__c;
                    modifiedOdsMap.get(ods.Id).Z_Condizioni_di_Pagamento__c = 'Condizioni in essere';
                    
                } else if (numRes > 1) {
                    
                    //La chiamata al WS ha restituito più di un risultato
                    modifiedOdsMap.get(ods.Id).Z_CodiceFatturazione__c = null;
                    modifiedOdsMap.get(ods.Id).Z_Condizioni_di_Pagamento__c = 'Condizioni in essere';
                    
                } else {
                    
                    //La chiamata al WS non ha restituito risultati
                    modifiedOdsMap.get(ods.Id).Z_CodiceFatturazione__c = mapOrigODS.get(ods.Id).Z_Provenienza__c!=Cost.ODS_PROVENIENZA_eCOMM? 
                                                                            utCS.Z_Cliente_Fatturazione_Generico__c: utCS.Z_CliFattGenEcomm__c;
                    modifiedOdsMap.get(ods.Id).Z_Condizioni_di_Pagamento__c = 'Bonifico anticipato';
                }
                
                nuoviCodiciFatt.addAll(codiciFattCurr);
            }
        }
        
        List<Z_CodiceFatturazione__c> vecchiCodFatt = [SELECT Id
                                                        FROM Z_CodiceFatturazione__c
                                                        WHERE Z_OrdineServizio__c IN :odsIds
        ];
        
        // cancellazione vecchi record...
        System.debug('-RB: vecchiCodFatt= ' + vecchiCodFatt);
        if (!vecchiCodFatt.isEmpty())
            delete vecchiCodFatt;

        // ... e inserimento dei nuovi
        System.debug('-RB: nuoviCodiciFatt= ' + nuoviCodiciFatt);
        if (!nuoviCodiciFatt.isEmpty())
            insert nuoviCodiciFatt;
            
        //Blocco esecuzione callout
        OrdineServizio.executingCallout = true;
        
        // aggiornamento ods
        update modifiedOdsMap.values();
    }
    // end
    
    /*
    //01/12/2015:ABorsani:logiche flusso importazione MAV
    public static void checkMAV(List<Z_OrdineServizio__c> listNew, Map<Id,Z_OrdineServizio__c> mapOld){
        
        Set<Id> setContractId   = new Set<Id>();
        Set<Id> setOdsMAV       = new Set<Id>();
        
        Z_OrdineServizio__c odsOld;
        for(Z_OrdineServizio__c ods: listNew){
            
            odsOld = mapOld.get(ods.Id);
            //if(ods.Z_FlussoIntegr__c)
            if(ods.Z_Richiesta_Fatturazione__c!=odsOld.Z_Richiesta_Fatturazione__c && ods.Z_Richiesta_Fatturazione__c){

                if(ods.Z_Contratto__c!=null)
                    setContractId.add(ods.Z_Contratto__c);

                setOdsMAV.add(ods.Id);
            }
        } //for(Z_OrdineServizio__c ods:

        if(!setOdsMAV.isEmpty()){
            
            //Blocco ODS affinché non ci siano altre operazioni in corso
            List<Z_OrdineServizio__c> listODSUpd = new List<Z_OrdineServizio__c>();
            for(Z_OrdineServizio__c ods: [select id, Stato__c
                                         from Z_OrdineServizio__c
                                         where id in :setOdsMAV
                                         for update]){
                                                            
                //Aggiornamento stato ODS
                if(ods.Stato__c==Cost.ODS_PREVENTIVATO){
                    ods.Stato__c    = Cost.ODS_REGISTRATO;
                    
                    listODSUpd.add(ods);
                }
            }
            
            //Verifico se ci sono dei contratti da attivare
            if(!setContractId.isEmpty()){
                
                List<Contract> listContr = new List<Contract>();
                for(Contract contr: [select id, Status
                                     from Contract
                                     where id in :setContractId and status=:Cost.CONTRACT_STATUS_BOZZA
                                     for update
                                    ]){
                                        
                    contr.Status = Cost.CONTRACT_STATUS_ATTIVATO;
                    listContr.add(contr);                       
                }
                
                if(!listContr.isEmpty())
                    update listContr;
            }
            
            if(!listODSUpd.isEmpty())
                update listODSUpd;
        
        } //if(!setOdsMAV.isEmpty())

    }
    */
    
    //12/02/2016:ABorsani: spostata logica dal trigger al'interno della classe
    public static void controllaFattPagam(List<Z_OrdineServizio__c> listNew, Map<Id,Z_OrdineServizio__c> mapOld){
        
        List<Z_OrdineServizio__c> lODSRichFatt  = new List<Z_OrdineServizio__c>();
        List<Z_OrdineServizio__c> lODSPagam     = new List<Z_OrdineServizio__c>();
        
        Set<Id> setContractId   = new Set<Id>();
        Utility__c utCS = Utility__c.getInstance();
        
        for (Z_OrdineServizio__c ods :listNew) {
            
            if (ods.Z_Richiesta_Fatturazione__c && mapOld.get(ods.Id).Z_Richiesta_Fatturazione__c == false) {
                system.debug('$$$ richiesta fatt');
                lODSRichFatt.add(ods);
                
                if(ods.Z_Contratto__c!=null)
                    setContractId.add(ods.Z_Contratto__c);
                
                //Aggiornamento stato ODS
                if(ods.Stato__c==Cost.ODS_PREVENTIVATO)
                    ods.Stato__c    = Cost.ODS_REGISTRATO;
                
                /*if(String.isBlank(ods.Z_CodiceFatturazione__c)){
                    ods.Z_CodiceFatturazione__c = ods.Z_Provenienza__c!=Cost.ODS_PROVENIENZA_eCOMM? 
                                                        utCS.Z_Cliente_Fatturazione_Generico__c: utCS.Z_CliFattGenEcomm__c;
                
                    if(ods.Z_Cliente__r.Z_Codice_Fiscale__c == null && ods.Z_Cliente__r.Z_Partita_IVA__c == null)
                        ods.Z_ClienteGenericoNonFatturabile__c = true;
                }*/         
            }
            
            // INIZIO - R.S. 20160204 - Valorizzazione del flag che serve per estrarre tutti gli OdS da inviare all'eCommerce per la notifica dell'avvenuto pagamento
            if (mapOld.get(ods.Id).Z_Importi_Fatturati__c != ods.Z_Importi_Fatturati__c) {
                //Z_OrdineServizio__c odsClone      = ods.clone(true, true);
                //odsClone.Z_Pagamento_effettuato__c    = true;
                //lODSPagam.add(odsClone);
                
                //lODSPagam.add(new Z_OrdineServizio__c(Id= ods.Id, Z_Pagamento_effettuato__c = true));
                ods.Z_Pagamento_effettuato__c = true;
            } 
            // FINE - R.S. 20160204 - Valorizzazione del flag che serve per estrarre tutti gli OdS da inviare all'eCommerce per la notifica dell'avvenuto pagamento
        }
        
        //Verifico se ci sono dei contratti da attivare
        if(!setContractId.isEmpty()){
            
            List<Contract> listContr = new List<Contract>();
            for(Contract contr: [select id, Status
                                 from Contract
                                 where id in :setContractId and status=:Cost.CONTRACT_STATUS_BOZZA
                                 for update
                                ]){
                                    
                contr.Status = Cost.CONTRACT_STATUS_ATTIVATO;
                listContr.add(contr);                       
            }
            
            if(!listContr.isEmpty())
                update listContr;
        }
        
        //if(!lODSRichFatt.isEmpty())
        //  richiediFatturazioneODS(lODSRichFatt);
        
        //if (!lODSPagam.isEmpty())
        //  update lODSPagam;
        
    }
    
    public static void richiediFatturazioneODS(List<Z_OrdineServizio__c> listNew, Map<Id,Z_OrdineServizio__c> mapOld){
        
        List<Z_OrdineServizio__c> lODSRichFatt  = new List<Z_OrdineServizio__c>();
        
        for (Z_OrdineServizio__c ods :listNew){
            
            system.debug('$$$ after update ods.Z_Richiesta_Fatturazione__c '+ods.Z_Richiesta_Fatturazione__c+
                        ' - mapOld.get(ods.Id).Z_Richiesta_Fatturazione__c '+mapOld.get(ods.Id).Z_Richiesta_Fatturazione__c);   
            
            if (ods.Z_Richiesta_Fatturazione__c && mapOld.get(ods.Id).Z_Richiesta_Fatturazione__c == false) {
                system.debug('$$$ richiesta fatt');
                lODSRichFatt.add(ods);
            }
        }
            
        if(!lODSRichFatt.isEmpty())
            richiediFatturazioneODS(lODSRichFatt);
    }
    
    // R. Scarcali 09/12/2015: la Richiesta Fatturazione parte automaticamente al passaggio da false a true del flag Z_RichiestaFatturazione__c
    public static void richiediFatturazioneODS(List<Z_OrdineServizio__c> lOds) {
        
        if(!runRichiestaFatt){
            
            runRichiestaFatt = true;
            
            Z_FatturaODS__c tmpFatt;
            Utility__c utCS = Utility__c.getInstance();
            List<Z_OrdineServizio__c> listODSFattGen = new List<Z_OrdineServizio__c>();
            List<Z_FatturaODS__c> lTmpFatt = new List<Z_FatturaODS__c>();
            Z_OrdineServizio__c tmpOds, OdsCli;

            Map<Id,Z_OrdineServizio__c> mapOrigODS  = new Map<Id,Z_OrdineServizio__c>(lOds);

            Map<Id, Z_OrdineServizio__c> mapODS = new Map<Id, Z_OrdineServizio__c>([
                                                            SELECT id, Z_Cliente__r.Z_Codice_Fiscale__c, Z_Cliente__r.Z_Partita_IVA__c,
                                                                    (select id, Z_RichiestaFatturazione__c, Z_Prodotto__c, Z_Prezzo_di_Listino__c, 
                                                                            Z_Ordine_di_servizio__c, Z_Importo__c, Z_Desc_Prodotto__c, Name, Z_ImportoFatturabile__c
                                                                    from Righe_Ordine_di_Servizio__r
                                                                    limit 1)
                                                            from Z_OrdineServizio__c
                                                            where id in :lOds]);
            
            for(Z_OrdineServizio__c ods: lOds){
                
                if(String.isBlank(ods.Z_CodiceFatturazione__c)){
                    
                    tmpOds = new Z_OrdineServizio__c(Id=ods.Id);
                    
                    tmpOds.Z_CodiceFatturazione__c = ods.Z_Provenienza__c!=Cost.ODS_PROVENIENZA_eCOMM? 
                                                        utCS.Z_Cliente_Fatturazione_Generico__c: utCS.Z_CliFattGenEcomm__c;
                    
                    odsCli = mapODS.get(ods.Id);
                    
                    if(odsCli.Z_Cliente__r.Z_Codice_Fiscale__c == null && odsCli.Z_Cliente__r.Z_Partita_IVA__c == null)
                        tmpOds.Z_ClienteGenericoNonFatturabile__c = true;
                        
                    listODSFattGen.add(tmpOds);
                }
                
                //12/04/2016:ABorsani:rimossa condizione !ods.Z_ClienteGenericoNonFatturabile__c
                if(!mapODS.get(ods.Id).Righe_Ordine_di_Servizio__r.isEmpty()) // R.S. 20160201 Task 80634 
                    lTmpFatt.add(new Z_FatturaODS__c(Z_RigaOrdineServizio__c    = mapODS.get(ods.Id).Righe_Ordine_di_Servizio__r[0].Id,
                                                    Z_OrdineServizio__c         = ods.Id,
                                                    Z_ImportoFattura__c         = ods.Z_Importo__c,
                                                    Z_DataRichiestaFattura__c   = DateTime.now()));
            }
            
            if (!listODSFattGen.isEmpty()) {
                
                system.debug('##### listODSFattGen: ' + listODSFattGen);
                upsert listODSFattGen;
            }
            
            if (!lTmpFatt.isEmpty()) {
                
                system.debug('##### PRIMA del salvataggio delle Fatture. tmpFatt: ' + lTmpFatt);
                
                integer i=0;
                //Creazione righe fattura ODS
                for(Database.UpsertResult ur: Database.upsert(lTmpFatt, false)){
                    if(!ur.isSuccess())
                        //Stampo messaggio di errore in modo più comprensibile all'utente
                        mapOrigODS.get(lTmpFatt[i].Z_OrdineServizio__c).addError(ur.getErrors()[0].getMessage());
                    
                    i++;
                }
            }
            
        }
    }
    
    /*
    // R. Scarcali 09/12/2015: la Richiesta Fatturazione parte automaticamente al passaggio da false a true del flag Z_RichiestaFatturazione__c
    public static void richiediFatturazioneODS(List<Z_OrdineServizio__c> lOds) {
        //Savepoint sp;
        //Database.UpsertResult[] urList;

        //16/02/2016:ABorsani:aggiunta per bloccare nuova generazione fatture ODS dal metodo checkMAV
        if(!runRichiestaFatt){
            
            runRichiestaFatt = true;
            
            Z_FatturaODS__c tmpFatt;
            Utility__c utCS = Utility__c.getInstance();
            List<Z_OrdineServizio__c> listODSFattGen = new List<Z_OrdineServizio__c>();
            List<Z_FatturaODS__c> lTmpFatt = new List<Z_FatturaODS__c>();
            Z_OrdineServizio__c tmpOds, odsUpd;

            Map<Id,Z_OrdineServizio__c> mapOrigODS  = new Map<Id,Z_OrdineServizio__c>(lOds);
            
            for (Z_OrdineServizio__c ods : [SELECT id,
                                                    (select id, Z_RichiestaFatturazione__c, Z_Prodotto__c, Z_Prezzo_di_Listino__c, 
                                                            Z_Ordine_di_servizio__c, Z_Importo__c, Z_Desc_Prodotto__c, Name, Z_ImportoFatturabile__c
                                                    from Righe_Ordine_di_Servizio__r
                                                    limit 1)
                                            from Z_OrdineServizio__c
                                            where id in :lOds]){
                
                tmpOds = mapOrigODS.get(ods.Id);
                odsUpd = null;
                
                if(String.isBlank(tmpOds.Z_CodiceFatturazione__c)){
                    odsUpd = new Z_OrdineServizio__c(Id=tmpOds.Id);
                    odsUpd.Z_CodiceFatturazione__c = tmpOds.Z_Provenienza__c!=Cost.ODS_PROVENIENZA_eCOMM? 
                                                            utCS.Z_Cliente_Fatturazione_Generico__c: utCS.Z_CliFattGenEcomm__c;
                }
                    
                // INIZIO - R.S. 20160201 Task 80634 

                system.debug('##### tmpOds.Z_Cliente__c: ' + tmpOds.Z_Cliente__c);
                if(tmpOds.Z_Cliente__c != null && tmpOds.Z_Cliente__r.Z_Codice_Fiscale__c == null && tmpOds.Z_Cliente__r.Z_Partita_IVA__c == null){
                    
                    odsUpd = odsUpd!=null? odsUpd : new Z_OrdineServizio__c(Id=tmpOds.Id);
                    odsUpd.Z_ClienteGenericoNonFatturabile__c = true;
                    //11/04/2016:ABorsani:abbasso il flag per evitare che scatti il batch di attivazione fattura
                    odsUpd.Z_Richiesta_Fatturazione__c = false;
                }

                if(odsUpd!=null)
                    listODSFattGen.add(odsUpd);
                // FINE - R.S. 20160201 Task 80634 
                    
                //La fatturazione viene inibita in mancanza di partita iva/codice fiscale
                if ((odsUpd== null || tmpOds.Z_Provenienza__c!=Cost.ODS_PROVENIENZA_eCOMM) && 
                    !tmpOds.Z_ClienteGenericoNonFatturabile__c && !ods.Righe_Ordine_di_Servizio__r.isEmpty()) // R.S. 20160201 Task 80634 
                            lTmpFatt.add(new Z_FatturaODS__c(Z_RigaOrdineServizio__c    = ods.Righe_Ordine_di_Servizio__r[0].Id,
                                                            Z_OrdineServizio__c     = ods.Id,
                                                            Z_ImportoFattura__c     = tmpOds.Z_Importo__c,
                                                            Z_DataRichiestaFattura__c = DateTime.now()));
                    
                // R.S. 20160201 Task 80634         
            }
*/
            /*
            for (Z_OrdineServizio__c ods :lOds) {
                List<FatturazioneODS.custFattODS> listFattODS = new List<FatturazioneODS.custFattODS>();
                
                boolean haRigheODS = false;
                
                for (Z_RigaOrdineServizio__c ros: [SELECT id, Z_RichiestaFatturazione__c, Z_Prodotto__c, Z_Prezzo_di_Listino__c, 
                                                            Z_Ordine_di_servizio__c, Z_Importo__c, Z_Desc_Prodotto__c, Name, Z_ImportoFatturabile__c
                                                   FROM Z_RigaOrdineServizio__c
                                                   WHERE Z_Ordine_di_servizio__c = :ods.Id]) {
                    
                    haRigheODS = true;
                    listFattODS.add(new FatturazioneODS.custFattODS(ros));
                }
                
                //Utilizzato per tracciare le richieste di fatturazione per operazioni NON interattive
                if (haRigheODS) {
                    if (String.isBlank(ods.Z_CodiceFatturazione__c)) {

                        Z_OrdineServizio__c odsClone = new Z_OrdineServizio__c(Id=ods.Id);
                        odsClone.Z_CodiceFatturazione__c = utCS.Z_Cliente_Fatturazione_Generico__c;
                        listODSFattGen.add(odsClone);
                        
                        // INIZIO - R.S. 20160201 Task 80634 

                        system.debug('##### ods.Z_Cliente__c: ' + ods.Z_Cliente__c);
                        if(ods.Z_Cliente__c != null && ods.Z_Cliente__r.Z_Codice_Fiscale__c == null && ods.Z_Cliente__r.Z_Partita_IVA__c == null)
                            odsClone.Z_ClienteGenericoNonFatturabile__c = true;

                        // FINE - R.S. 20160201 Task 80634 
                                            
                    }
                }
                
                if (!ods.Z_ClienteGenericoNonFatturabile__c) { // R.S. 20160201 Task 80634 
                    tmpFatt = listFattODS.get(0).fattOds;
                    tmpFatt.Z_ImportoFattura__c = ods.Z_Importo__c;
                    tmpFatt.Z_DataRichiestaFattura__c = DateTime.now();
                    lTmpFatt.add(tmpFatt);
                } // R.S. 20160201 Task 80634 

            }
            */
            
/*
            if (!listODSFattGen.isEmpty()) {
                
                system.debug('##### listODSFattGen: ' + listODSFattGen);
                upsert listODSFattGen;
            }
            
            if (!lTmpFatt.isEmpty()) {
                
                system.debug('##### PRIMA del salvataggio delle Fatture. tmpFatt: ' + lTmpFatt);
                
                integer i=0;
                //Creazione righe fattura ODS
                for(Database.UpsertResult ur: Database.upsert(lTmpFatt, false)){
                    if(!ur.isSuccess())
                        //Stampo messaggio di errore in modo più comprensibile all'utente
                        mapOrigODS.get(lTmpFatt[i].Z_OrdineServizio__c).addError(ur.getErrors()[0].getMessage());
                    
                    i++;
                }
            }
        }
    }
*/
}