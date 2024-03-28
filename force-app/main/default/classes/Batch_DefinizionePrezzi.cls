/**
*   Autore:         Andrea Borsani
*   Data creazione: 25/01/2018
*   Descrizione:    Richiamato dalla pagina Offerta_ManagePriceFast
*                   qualora vi sia un numero di righe da elaborare
*
**/
global class Batch_DefinizionePrezzi implements Database.Batchable<SObject>, Database.stateful {

    global Param param;

    global Batch_DefinizionePrezzi(){
        
        param = new Param();
    }
    
    global Batch_DefinizionePrezzi(Param param){
        
        this.param = param;
    }

    global Database.Querylocator start(Database.BatchableContext bc){
        
        if(param.isManodopera)
            return Database.getQueryLocator([select id, Z_CostoManodoperaSTC__c
                                                 from Z_RigaOfferta__c
                                                 where Z_Offerta__c = :param.idOfferta and Z_GruppOfferta__r.Z_QuadroMontatoCablato__c = true]);
        else
            if(param.isMarginalitaGG)
                return Database.getQueryLocator([select Id, Z_MargineMedioGG__c, Z_PrezzoGG__c, Z_Margine__c, Z_PrezzoVendita__c,
                                                        Z_PrezzoListino__c, Z_GruppOfferta__c, Z_GruppOfferta__r.Z_Margine__c
                                                 from Z_RigaOfferta__c
                                                 where Z_Offerta__c = :param.idOfferta]);
        else
            return Database.getQueryLocator([select Id, Z_GruppOfferta__c
                                                 from Z_RigaOfferta__c
                                                 where Z_Offerta__c = :param.idOfferta]);
    }
    
    global void execute(Database.BatchableContext bc, List<Z_RigaOfferta__c> listRigaOff){
        
        if(param.isManodopera){ //E' richiesto solo l'aggiornamento del costo della manodopera
            
            decimal costoManodopera = param.pveg.costoManodoperaSTC;
            
            for(Z_RigaOfferta__c rigaOff: listRigaOff)
                Util_OffertaManageCalcoli.calcoloManodopera(rigaOff, costoManodopera);
                
            //Aggiornamento righe
            update listRigaOff;
            
        }else
            if(param.isMarginalitaGG){ //E' richiesto solo l'aggiornamento della marginalità GG
                
                Map<Id, Z_Gruppo_Offerta__c> mapGrpOff = new Map<Id, Z_Gruppo_Offerta__c>();
                
                decimal margMedGG       = param.pveg.margMedGG;
                boolean isActiveMargine = param.pveg.isActiveMargine;
                
                for(Z_RigaOfferta__c rigaOff: listRigaOff){
                    
                    //Preparazione gruppi da aggiornare
                    if(!mapGrpOff.containsKey(rigaOff.Z_GruppOfferta__c))
                        mapGrpOff.put(rigaOff.Z_GruppOfferta__c, new Z_Gruppo_Offerta__c(id=rigaOff.Z_GruppOfferta__c,
                                                                                        Z_MargineMedioGG2__c= margMedGG));
                    
                    //Valorizzazione marginalità sulle righe
                    Util_OffertaManageCalcoli.calcoloMarginalitaGG(rigaOff, margMedGG, isActiveMargine);
                }
                
                //Aggiornamento righe
                update listRigaOff;
            
                //Aggiornamento gruppi
                update mapGrpOff.values();
            }
        else{   //Salvataggio normale
            
            Offerta_ManagePriceFast.ParamValEconGruppi  pveg            = param.pveg;
            
            Map<Id, Offerta_ManagePriceFast.CustGrpOff> mapCustGroupPage    = new Map<Id, Offerta_ManagePriceFast.CustGrpOff>();
            List<Offerta_ManagePriceFast.CustGrpOff>    listAllGruppiPage   = pveg.gruppi,
                                                        listCurrGruppi;
                                                    
            Map<Id, Offerta_ManagePriceFast.CustGrpOff> mapCurrGruppi   = new Map<Id, Offerta_ManagePriceFast.CustGrpOff>();
            
            //Preparazione gruppi in mappa
            for(Offerta_ManagePriceFast.CustGrpOff cGrpOff: listAllGruppiPage)
                if(cGrpOff.grpOff!=null && cGrpOff.grpOff.Id!=null)
                    mapCustGroupPage.put(cGrpOff.grpOff.Id, cGrpOff);
            
            system.debug('$$$ mapCustGroupPage.keySet() '+mapCustGroupPage.keySet());
            
            //Individuazione gruppi relativi alle righe offerta elaborate
            if(!mapCustGroupPage.isEmpty()){
                
                //Aggiornamento costo manodopera sulle righe e aggiornamento flag QMC per i gruppi delle righe interessate
                Id grpKeyId;
                
                for(Z_RigaOfferta__c rigaOff: listRigaOff){
                    
                    grpKeyId = rigaOff.Z_GruppOfferta__c;
                    
                    //system.debug('$$$ grpKeyId '+grpKeyId+' - mapCurrGruppi.keySet() '+mapCurrGruppi.keySet()+
                    //          ' - mapCustGroupPage.keySet() '+mapCustGroupPage.keySet());
                    
                    if(!mapCurrGruppi.containsKey(grpKeyId) && mapCustGroupPage.containsKey(grpKeyId))
                        mapCurrGruppi.put(grpKeyId, mapCustGroupPage.get(grpKeyId));
                        
                } //for(Z_RigaOfferta__c rigaOff
                
                listCurrGruppi = mapCurrGruppi.values();
                
            } //if(!mapCustGroupPage.isEmpty())
            
            if(listAllGruppiPage!=null){
            
                if(param.isUpdManodoperaAndQMC){
                
                    if(!mapCustGroupPage.isEmpty()){
                        
                        List<Z_Gruppo_offerta__c> listGrpOff    = new List<Z_Gruppo_offerta__c>();
                        Map<Id, Decimal> mapGrpManodopera       = new Map<Id, Decimal>();
                        
                        Util_OffertaManageCalcoli.preparaGruppiCostoManodopera(listCurrGruppi, mapGrpManodopera, listGrpOff);
                        
                        //Applicazione costo manodopera
                        for (Z_RigaOfferta__c rigaOff : listRigaOff)
                            Util_OffertaManageCalcoli.calcoloManodopera(new Z_RigaOfferta__c(Id= rigaOff.id), mapGrpManodopera.get(rigaOff.Z_GruppOfferta__c));
                        
                        system.debug('### Batch_DefPrezzi:execute:mapGrpManodopera '+mapGrpManodopera);
                        
                        //03/08/2018:ABorsani: aggiunto altrimenti non viene applicata la manodopera
                        pveg.mapGrpManodopera.putAll(mapGrpManodopera);
                        //
                        
                        update listRigaOff;
                        
                        update listGrpOff;
                        
                    } //if(!mapCustGroupPage.isEmpty())
                
                }else
                    if(param.isUpdValoriEconomiciGruppi){
                        
                        //Estrazione costi dai gruppi
                        Map<Id, Z_Gruppo_offerta__c> mapGrpOff = Util_OffertaManageCalcoli.getGruppiValoriEconomici(param.idOfferta);
                        
                        Util_OffertaManageCalcoli.applicaValoriEconomiciGruppi(listCurrGruppi, mapGrpOff, pveg);
                        
                }else
                    if(param.isUpdGrpRigheFinale){
                        
                        //Estrazione costi dai gruppi
                        Map<Id, Z_Gruppo_offerta__c> mapGrpOff = Util_OffertaManageCalcoli.getGruppiValoriEconomici(param.idOfferta);
                        
                        Set<Id> setGrpId    = mapCurrGruppi.keySet();
                        Id idOfferta        = param.idOfferta;
                        
                        boolean isApplicaValore = pveg.isApplicaValore;
                        
                        system.debug('$$$ setGrpId '+setGrpId+' - idOfferta '+idOfferta);
                        
                        String rigaOffertaQuery = Util_OffertaManageCalcoli.getQueryValEconomRighe()+                                                                                                                           +
                                                  'WHERE  Z_Offerta__c = :idOfferta '+
                                    (!isApplicaValore ? 'AND Z_GruppOfferta__c in :setGrpId ' : '')                                                                                                       +
                                                  'for update';
                        
                        List<Z_RigaOfferta__c> rigaOffertaList = Database.query(rigaOffertaQuery);
                        
                        pveg.listRigheToUpd.clear();
                        
                        //05/02/2018:ABorsani:aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                        //Estrazione gruppi rimanenti
                        //Map<Id, Z_Gruppo_offerta__c> mapOtherGruppi = new Map<Id, Z_Gruppo_offerta__c>();                     
                        //Util_OffertaManageCalcoli.estrazioneGruppiRimanenti(mapOtherGruppi, mapCurrGruppi.keySet(), mapGrpOff);
                        //
                        
                        Util_OffertaManageCalcoli.applicaValoriEconomiciRighe(mapCurrGruppi, //mapOtherGruppi, 
                                                                                mapGrpOff, rigaOffertaList, pveg);
                        /*Dario Buitta 2023-08-03 Pulizia
                        //****** Elaborazione prodotti commissioning ******
                        List<Z_ProdottoServizio__c> listProdServ = new List<Z_ProdottoServizio__c>();
                        
                        List<Util_OffertaManageCalcoli.CustGrpComm>  listGrpComm = pveg.listGrpComm;


                        Util_OffertaManageCalcoli.elaboraCommissioning(listProdServ, listGrpComm);

                        //Aggiorno i prodotto di commissioning
                        update listProdServ;*/

                        update pveg.listRigheToUpd;

                        Offerta_ManagePriceFast.CustOff offerta = pveg.offerta;

                        //Aggiorno l'offerta
                        //Recupero i campi presenti nell'eventuale fieldSet per comporre la query dinamica
                        String queryOff = 'SELECT Id';

                        List<String> listFsmNameOff = new List<String>();

                        Util_OffertaManageCalcoli.recuperaCampiOffertaDaFieldSet(offerta, listFsmNameOff);
                        for(String fieldName: listFsmNameOff)
                            queryOff += ','+fieldName;

                        queryOff += ' FROM Z_Offerta__c WHERE Id = :idOfferta';// for update';

                        //Recupero l'offerta
                        List<Z_Offerta__c> tmpOff = Database.query(queryOff);

                        Util_OffertaManageCalcoli.valorizzaCampiOffertaDaFieldSet(offerta, tmpOff, listFsmNameOff);

                        update tmpOff;
                    }

            } //if(listAllGruppiPage!=null)

        }
    }

    global void finish(Database.BatchableContext bc){

        //Check errori
        //Verifico eventuali errori all'interno del batch
        AsyncApexJob aaj = [SELECT Id, NumberOfErrors, CreatedBy.Email
                            FROM AsyncApexJob
                            WHERE Id =:bc.getJobId() and jobType!='BatchApexWorker'];

        List<Z_Offerta__c> listOff = [select id
                                        from Z_Offerta__c
                                        where id= :param.idOfferta];
        if(!lisToff.isEmpty()){

            //Invio l'email con l'esito del batch in caso di errore
            if(aaj.NumberOfErrors>0){

                //Stop esecuzione batch
                preparazioneInvioEmail(true);

            }else
                gestioneFineBatch_Success();

        } //if(!lisToff.isEmpty())

    }

    void gestioneFineBatch_Success(){

        if(param.isUpdManodoperaAndQMC){

            //Rilancio batch per passaggio successivo
            param.isUpdManodoperaAndQMC         = false;
            param.isUpdValoriEconomiciGruppi    = true;
            Database.executeBatch(new Batch_DefinizionePrezzi(param));

        }else
            if(param.isUpdValoriEconomiciGruppi){

                //Rilancio batch per passaggio successivo
                param.isUpdValoriEconomiciGruppi    = false;
                param.isUpdGrpRigheFinale           = true;
                Database.executeBatch(new Batch_DefinizionePrezzi(param));

        }else
            if(param.idOfferta!=null)
                //Invio mail
                preparazioneInvioEmail(false);

    }

    void preparazioneInvioEmail(boolean isError){

        Messaging.SingleEmailMessage mail;
        List<Messaging.SingleEmailMessage> listMail = new List<Messaging.SingleEmailMessage>();

        //*** ESTRAZIONE MODELLI DI POSTA PER LA NOTIFICA ***
        Email__c emCS = Email__c.getInstance();
        List<String> listETNames = new List<String>();

        if(emCS.MailRevOffProdKO__c!=null)
            listETNames.add(emCS.MailBatchDefPrezziFail__c);

        if(emCs.MailRevOffProdOK__c!=null)
            listETNames.add(emCS.MailBatchDefPrezziSucc__c);

        Id etOKId, etKOId, etId;
        for(EmailTemplate et: [select id, developername
                               from EmailTemplate
                               where developerName in :listETNames])
            if(et.developerName==emCS.MailBatchDefPrezziFail__c)
                etKOId = et.Id;
            else
                if(et.developerName==emCS.MailBatchDefPrezziSucc__c)
                    etOKId= et.Id;

        String body;
        etId = isError? etKOId: etOKId;

        system.debug('$$$ etId '+etId+' - etKOId '+etKOId+' - etOKId '+etOKId);

        mail = new Messaging.SingleEmailMessage();
        mail.setTargetObjectId(UserInfo.getUserId());
        mail.setWhatId(param.idOfferta);

        mail.setUseSignature(false);
        mail.setSaveAsActivity(false);

        if(etId!=null){
            mail.setTemplateId(etId);
            listMail.add(mail);
        }

        //Sblocco offerta
        update new Z_Offerta__c(Id= param.idOfferta,
                                Z_MassProcessing__c = false);

        if(!listMail.isEmpty())
            Messaging.sendEmail(listMail);

    }

    global class Param{

        public id       idOfferta;

        public boolean  isManodopera    = false;
        public boolean  isMarginalitaGG = false;

        public boolean  isUpdManodoperaAndQMC       = false;
        public boolean  isUpdValoriEconomiciGruppi  = false;
        public boolean  isUpdGrpRigheFinale         = false;

        public boolean  isSaveByPrice   = false;
        public boolean  isSaveByDiscount= false;
        public boolean  isSaveByMargin  = false;

        public Offerta_ManagePriceFast.ParamValEconGruppi pveg;

    }

}