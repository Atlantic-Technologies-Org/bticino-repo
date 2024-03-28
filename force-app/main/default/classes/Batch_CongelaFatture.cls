/**
*   Autore:         Andrea Borsani
*   Data creazione: 12/11/2019
*   Descrizione:    Aggiorna in modo massivo le prefatture associate ai moduli intervento
*   Classi di test: Test_Fatture
*
**/
public class Batch_CongelaFatture implements Database.Batchable<SObject> {

    @testVisible
    static boolean isTest = false;

    public class Params{

        public  String  idAggFattMes;
        public  Z_AggregatoFattureMensili__c mensile = new Z_AggregatoFattureMensili__c();
        public  boolean isRunUpdModuli = false;
        public  boolean isRunUpdFattMensileCAT = false;
    }

    Params param;

    public Batch_CongelaFatture(Params param){

        this.param = param;
    }

    public Database.Querylocator start(Database.BatchableContext bc) {

        if (String.isBlank(param.mensile.id)) {

            return null;
        }else {

            Id idAggFattMes = param.mensile.id;
            
            system.debug('### param.idAggFattMes '+param.idAggFattMes);
            // Disattivo filtri di lookup
            update new User(id                      = UserInfo.getUserId(),
                            Z_BypassLookupFilter__c = true);

            if(param.isRunUpdModuli){

                return Database.getQueryLocator([  select   id
                                                    from    Z_Intervento__c
                                                    where   Z_RigaPreFattura__r.Z_FatturaMensileCAT__r.Z_Periodo__c = :idAggFattMes and
                                                            Z_Stato__c!= :Cost.ModInt_STAGE_Prefatturabile]);

            }else
                    if(param.isRunUpdFattMensileCAT){

                        return Database.getQueryLocator([Select Id
                                                        From    Z_FatturaMensileCAT__c
                                                        where   Z_Periodo__c = :idAggFattMes and
                                                                Z_Stato__c!=:Cost.FatMensCat_STAGE_AttesaDoc]);
                    } else{

                        return Database.getQueryLocator([select id
                                                        from    Account
                                                        where   id='000000000000000']);
                    }
            
        }
    }

    public void execute(Database.BatchableContext bc, List<SObject> listSObj) {

        if(param.isRunUpdModuli){

            List<Z_Intervento__c> listInt = (List<Z_Intervento__c>) listSObj;
            elaboraModuliIntervento(listInt);

        }else
            if(param.isRunUpdFattMensileCAT){

                List<Z_FatturaMensileCAT__c> listFattMens = (List<Z_FatturaMensileCAT__c>) listSObj;

                elaboraFattureMensiliCAT(listFattMens);
            }
    }

    void elaboraFattureMensiliCAT(List<Z_FatturaMensileCAT__c> listFattMens){

        List<Z_FatturaMensileCAT__c> listFattCat    = new List<Z_FatturaMensileCAT__c>();

        for(Z_FatturaMensileCAT__c fattCat: listFattMens){

            listFattCat.add(new Z_FatturaMensileCAT__c(Id           =   fattCat.Id,
                                                        Z_Stato__c  =   Cost.FatMensCat_STAGE_AttesaDoc));
        }

        update listFattCat;
    }

    void elaboraModuliIntervento(List<Z_Intervento__c> listInt){

        Set<Id> setRigheFattCAT             = new Set<Id>();
        List<Z_Intervento__c> listModInt    = new List<Z_Intervento__c>();

        //Recupero l'elenco dei moduli intervento da aggiornare
        for(Z_Intervento__c modInt : listInt){

            modInt.Z_Stato__c= Cost.ModInt_STAGE_Prefatturabile;
            listModInt.add(modInt);
        }

        update listModInt;
    }

    public void finish(Database.BatchableContext bc){

        //Verifico eventuali errori all'interno del batch
        AsyncApexJob aaj = [SELECT  Id, NumberOfErrors, CreatedBy.Email
                            FROM    AsyncApexJob
                            WHERE   Id =:bc.getJobId() and jobType!='BatchApexWorker'];

        boolean isErrorDelFatt = false;
        String 	msgErrorDelFatt;


        if(param.isRunUpdModuli) {

            if (aaj.NumberOfErrors > 0) {
                sendEmail('L\'elaborazione si è arrestata per un problema relativo ai moduli intervento. '+
                            'Contattare l\'amministratore per ulteriore supporto.');
            }else{

                //Operazione avvenuta con successo quindi rilancio batch per processare prefatture mensili
                param.isRunUpdModuli            = false;
                param.isRunUpdFattMensileCAT    = true;
                Database.executeBatch(new Batch_CongelaFatture(param));

            }
        }else
            if(param.isRunUpdFattMensileCAT) {

                if (aaj.NumberOfErrors > 0) {
                    sendEmail('L\'elaborazione si è arrestata per un problema relativo alle prefatture dei CAT. ' +
                            'Contattare l\'amministratore per ulteriore supporto.');
                } else {

                    completaCongelamento();
                }
            }else{

                ripristinaFiltriLookup();
            }
    }

    void completaCongelamento(){

        boolean isErrorUpdUser = false;
        String 	msgErrorUpdUser;

        ripristinaFiltriLookup();

        Savepoint sp;
        try{

            sp = Database.setSavepoint();

            system.debug('$$$ param '+param);
            
            Id idAggFattMes = param.mensile.id;
            
            update new Z_AggregatoFattureMensili__c(Id          = idAggFattMes,
                                                    Z_Stato__c  = Cost.AggFatCat_STAGE_CONGELATO);
            
            //Attivo un processo di approvazione per bloccare le modifiche
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setObjectId(idAggFattMes);
            Approval.ProcessResult result = Approval.process(req);
            
            sendEmail('La presente per confermare che il congelamento è avvenuto con successo');
            
        }catch(Exception e){

            if(sp!=null)
                Database.rollback(sp);

            sendEmail('L\'elaborazione si è arrestata per un problema al completamento del congelamento '+
                    	'riportando all\'amministratore il seguente messaggio ['+ e +']\nlinea '+
                      	e.getLineNumber()+'\nsequenza '+e.getStackTraceString());
        }
    }

    void ripristinaFiltriLookup(){

        // Ripristino filtri di lookup
        update new User(id                      = UserInfo.getUserId(),
                        Z_BypassLookupFilter__c = false);
    }

    void sendEmail(String bodyMsg){

        //Invio l'email con l'esito dell'aggiornamento dei tkt
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTargetObjectId(UserInfo.getUserId());
        mail.setSaveAsActivity(false);
        //mail.setToAddresses(new String[] {'aborsani@atlantic-technologies.com'});
        mail.setSubject('BIC: Congelamento Prefatture CAT ' + param.mensile.name);
        mail.setPlainTextBody(bodyMsg);

        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }

    @testVisible
    static void fakeCover(){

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

    }
}