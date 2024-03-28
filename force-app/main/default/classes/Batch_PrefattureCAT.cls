/**
*   Autore:         Andrea Borsani
*   Data creazione: 11/11/2019
*   Descrizione:    Genera in modo massivo le prefetture associate ai moduli intervento
*   Classi di test: Test_Fatture
*
**/

public class Batch_PrefattureCAT implements Database.Batchable<SObject> {

    @testVisible
    static boolean isTest = false;

    public class Params{

        public  String  yearSelected;
        public  String  monthSelected;

        public  Map<Id,Account> mapCAT  = new Map<Id,Account>();

        public  Z_AggregatoFattureMensili__c 	mensile     = new Z_AggregatoFattureMensili__c();
        public  List<Z_FatturaMensileCAT__c> 	listFatture = new List<Z_FatturaMensileCAT__c>();

    }

    Params param;

    public Batch_PrefattureCAT(Params param){

        this.param = param;
    }

    public Database.Querylocator start(Database.BatchableContext bc) {

        if (param.mensile==null) {

            return null;
        }else {

            // primo giorno del mese specificato
            Date dtMonthStart = Date.newInstance(Integer.valueOf(param.yearSelected), Integer.valueOf(param.monthSelected),1);

            //primo giorno del mese successivo, per limitare la query sui moduli intervento
            Date dtMonthEnd = dtMonthStart.addMonths(1);
            system.debug('$$$ dtMonthStart '+dtMonthStart +' - dtMonthEnd '+dtMonthEnd);

            //Recupero l'elenco dei moduli
            String  modIntApprov    =   Cost.ModInt_STAGE_APPROVATO,
                    ddtChiuso       =   Cost.DDT_STAGE_CHIUSO;

            Set<Id> setCatId = param.mapCAT.keySet();
            system.debug('### Batch_PrefettureCAT.Start() - setCatId '+setCatId);

            String queryModInt ='SELECT Id, Z_CAT__c, Z_Importo__c, Z_Spese__c, Z_Tipo_Intervento__c ' +
                                'FROM Z_Intervento__c '+
                                (isTest? '' :
                                    'WHERE Z_RigaPreFattura__c = null AND Z_Stato__c = :modIntApprov '+
                                    ' and Z_DataIntervento__c< :dtMonthEnd '+
                                    ' AND Z_CAT__c in :setCatId'+
                                    ' AND (Z_NumArticoliSped__c = 0 OR (Z_NumArticoliSped__c > 0 AND Z_DDT__c <> null AND Z_DDT__r.Z_Stato__c = :ddtChiuso))'
                                );

            return Database.getQueryLocator(queryModInt);
        }
    }

    public void execute(Database.BatchableContext bc, List<Z_Intervento__c> listModInt) {

        Map<String,List<Z_Intervento__c>> mapCatMod = new Map<String,List<Z_Intervento__c>>();

        for (Z_Intervento__c modInt :listModInt){

            Util_Maps.groupObjectByKey(mapCatMod, modInt, modInt.Z_CAT__c);
        }

        Map<String,Z_RigheFatturaCAT__c> mapRighe = new Map<String,Z_RigheFatturaCAT__c>();

        generaRigheFattura(mapRighe, mapCatMod);

        associaModuloRigaFattura(listModInt, mapRighe);

    }

    void associaModuloRigaFattura(List<Z_Intervento__c> listModInt, Map<String,Z_RigheFatturaCAT__c> mapRighe){

        Id tmpModIntId;
        List<Z_Intervento__c> listModIntUpd = new List<Z_Intervento__c>();

        // Aggiorno i moduli intervento legandoli alle righe
        for (Z_Intervento__c interv : listModInt) {

            tmpModIntId = interv.Id;
            if (mapRighe.containsKey(tmpModIntId)){

                listModIntUpd.add(new Z_Intervento__c(  Id                  = tmpModIntId,
                                                        Z_RigaPreFattura__c = mapRighe.get(tmpModIntId).Id));
            }
        }

        update listModIntUpd;
    }

    void generaRigheFattura(Map<String,Z_RigheFatturaCAT__c> mapRighe, Map<String,List<Z_Intervento__c>> mapCatMod){

        Z_RigheFatturaCAT__c tmpRigaFattCAT;

        String mensileName = param.mensile.Name;

        for(Z_FatturaMensileCAT__c fmCAT: param.listFatture){

            if(mapCatMod.containsKey(fmCAT.Z_CAT__c)){

                for (Z_Intervento__c mod : mapCatMod.get(fmCAT.Z_CAT__c)) {

                    //23/12/2011:ABorsani: aggiunto campo Z_Tipo_Intervento__c
                    tmpRigaFattCAT = new Z_RigheFatturaCAT__c(  Name                    = mensileName,
                                                                Z_ModuloIntervento__c 	= mod.Id,
                                                                Z_TotaleInterventi__c 	= mod.Z_Importo__c,
                                                                Z_Spesa__c 				= mod.Z_Spese__c,
                                                                Z_FatturaMensileCAT__c 	= fmCAT.Id,
                                                                Z_Tipo_Intervento__c 	= mod.Z_Tipo_Intervento__c);
                    mapRighe.put(mod.Id,tmpRigaFattCAT);
                }
            }
        }

        insert mapRighe.values();
    }

    public void finish(Database.BatchableContext bc){

        boolean isErrorUpdUser = false;
        String 	msgErrorUpdUser;
        
        try{
            
            //Riabbasso il flag Z_BypassLookupFilter__c alla fine del processo
            update new User(id 						= UserInfo.getUserId(),
							Z_BypassLookupFilter__c = false);
            
        }catch(Exception e){
            isErrorUpdUser = true;
            msgErrorUpdUser = ''+e;
        }
        
        //Verifico eventuali errori all'interno del batch
        AsyncApexJob aaj = [SELECT  Id, NumberOfErrors, CreatedBy.Email
                            FROM    AsyncApexJob
                            WHERE   Id =:bc.getJobId() and jobType!='BatchApexWorker'];

        boolean isErrorDelFatt = false;
        String 	msgErrorDelFatt;

        if(aaj.NumberOfErrors>0)
            try{
                //Cancello la fattura CC
                delete param.mensile;
            }catch(Exception e){
                isErrorDelFatt = true;
                msgErrorDelFatt	= ''+e;
            }

        //Invio l'email con l'esito dell'aggiornamento dei tkt
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTargetObjectId(UserInfo.getUserId());
        mail.setSaveAsActivity(false);
        mail.setSubject('BIC: Associazione Prefatture CAT ' + param.mensile.name);
        mail.setPlainTextBody('La generazione della prefatturazione CAT '+
                                (aaj.NumberOfErrors==0? ' è avvenuta correttamente ':
                                    ('NON è avvenuta per un problema sul blocco di '+aaj.NumberOfErrors+' moduli intervento. '+
                                        (isErrorDelFatt?
                                                ('A causa del seguente motivo non è stato possibile rimuovere la prefattura appena generata:'+
                                                        msgErrorDelFatt+'. Cancellare manualmente la prefattura e rigenerarla.')
                                                :''
                                        )+ 'Contattare l\'amministratore di sistema.'
                                    )
                                )
        );

        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}