/*
*	Autore:         Andrea Borsani
*	Data creazione: 25/11/2019
*	Descrizione:    contiene le logiche richiamate dai trigger dell'oggetto task
*   Classi di test: TestClassTask, Test_CallCenter_NoData
*
**/
public class TaskHandler {

    public static final String SendMailImportFattErrMsg = 'Modello email mancante: contattare l\'amministratore di sistema';

    //25/11/2019:ABorsani:sostituisce trigger Task_AI_SendMailImportFatt
    public static void Task_AI_SendMailImportFatt (List<Task> listNew, Map<Id, Task> mapOld){

        List<Task> listTask =   new List<Task>();
        Set<Id> setIdOpp    =   new Set<Id>();

        for(Task tObj: listNew){

            if(tObj.Subject!=null && tObj.Subject.toLowerCase().contains(Cost.TASK_CONF_FATT_TRATT) &&
                tObj.Status==Cost.TASK_STAGE_COMPLETATA){

                listTask.add(tObj);
                setIdOpp.add(tObj.WhatId);
            }
        }

        if(!setIdOpp.isEmpty()) {

            Set<Id> setOwnerId = new Set<Id>();

            //Recupero le trattative presenti nel set
            List<Trattativa__c> listOpp = [ select id, Name, OwnerId
                                            from Trattativa__c
                                            where id in :setIdOpp];
            for(Trattativa__c trat: listOpp){

                setOwnerId.add(trat.OwnerId);
            }

            Map<Id, User> mapUser = new Map<Id, User>([select   id
                                                        from    User
                                                        where   isActive = true and Z_InviaMailFatturato__c = true]);

            List<Messaging.SingleEmailMessage> listMail = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage mail;

            //Recupero email template
            List<EmailTemplate> listET = [  select  id
                                            from    EmailTemplate
                                            where   developerName=:Email__c.getInstance().MailConfFattPeriodo__c];
            if(listET.isEmpty()){

                for(Task task: listTask){
                    task.addError(SendMailImportFattErrMsg);
                }
            }else{

                String etId = listET[0].Id;
                String sender = UserInfo.getName();

                for (Trattativa__c trat : listOpp) {

                    if (mapUser.containsKey(trat.OwnerId)) {

                        mail = new Messaging.SingleEmailMessage();
                        mail.setTargetObjectId(trat.OwnerId);
                        mail.setWhatId(trat.Id);
                        mail.setTemplateId(etId);
                        mail.setSenderDisplayName(sender);
                        mail.setUseSignature(false);
                        mail.setSaveAsActivity(false);
                        listMail.add(mail);
                    }
                }

                Messaging.sendEmail(listMail);
            }
        }
    }

    /*
    *   Autore:         Federica Trapani
    *   Data creazione: 27/07/2018
    *   Descrizione:    Gestione campo Nuovo Impianto Figlio
    *                   Creare su Attività un nuovo campo "Numero impianto figlio"
    *                   Quando si crea una nuova attività con What.Type = 'Impianto critico'
    *                   valorizzare il nuovo campo con <Numero Impianto Critico>+"."+
    *                   numero incrementale sui task legati all'impianto Numerazione figlio impianto (MKT-001.001)
    */
    public static void CreaImpiantoFiglio(List<Task> listTask, Map<Id, Task> mapOld){

        System.debug('##############START TriggerTask##############');

        List<Task> taskNewList = listTask;
        Set<Id> setIdTask = new Set<Id>();
        for(Task tObj : taskNewList ){
            setIdTask.add(tObj.Id);
        }

        //gestire inserimento singolo ed inserimento multiplo
        Set<Id> setIdTaskImpiantoCritico = new Set<Id>();
        Set<Id> setIdImpiantiCritici = new Set<Id>();
        List<Task> taskCriticiList = new List<Task>();

        for(Task tObj : taskNewList){
            if(tObj.Subject==Cost.subjectImpFiglio){
                setIdTaskImpiantoCritico.add(tObj.Id); //recupero i task provenienti da impianto critico
                setIdImpiantiCritici.add(tObj.WhatId); //recupero gli id degli impianti critici
                taskCriticiList.add(tObj); //popolo la lista solo di impianti figli
            }
        }

        //recupero i codici Impianto
        Map<Id,String> mappingNomeImpianto          = new Map<Id,String>();
        Map<Id,String> mappingSommaTask4Impianto    = new Map<Id,String>();

        for(Z_ImpCritico__c impianto:[  SELECT  Id, Z_CodiceImpianto__c, Z_SommaTaskImpiantiCritici__c
                                        FROM    Z_ImpCritico__c
                                        WHERE   Id in :setIdImpiantiCritici]){

            mappingNomeImpianto.put(impianto.Id,impianto.Z_CodiceImpianto__c);
            mappingSommaTask4Impianto.put(impianto.Id,impianto.Z_SommaTaskImpiantiCritici__c);
        }

        //conto tutti i task degli impianti critici e li mappo //
        /*
        Map<Id,Integer> mapTaskImpianti = new Map<Id,Integer>();
        AggregateResult[] countTask4Impianto = [SELECT  WhatId, COUNT(Id) countTask
                                                FROM    Task
                                                WHERE   WhatId IN :setIdImpiantiCritici AND Subject='Impianto Figlio'
                                                GROUP BY WhatId];
        for(AggregateResult ar : countTask4Impianto){
          mapTaskImpianti.put((Id)ar.get('WhatId'), (Integer)ar.get('countTask'));
        }
        */

        System.debug('mappingNomeImpianto ' + mappingNomeImpianto);
        //System.debug('mapTaskImpianti ' + mapTaskImpianti);

        List<Task> taskToUpdateList = new List<Task>();
        Set<Z_ImpCritico__c> impiantiSet = new Set<Z_ImpCritico__c>();
        Integer addImpianto = 1;

        if(!mappingSommaTask4Impianto.isEmpty()){
            for(Task tObj: taskCriticiList){
                //recupero il numero dei precedenti impianti
                String originalSumTask = String.isNotBlank(mappingSommaTask4Impianto.get(tObj.WhatId))?
                                                mappingSommaTask4Impianto.get(tObj.WhatId):'000';

                Integer countTask = Integer.valueOf(originalSumTask);

                //Integer countTask = mapTaskImpianti.get(t.WhatId)!=null?mapTaskImpianti.get(t.WhatId):0;
                //faccio i calcoli dei task per impianto
                countTask+=addImpianto;
                String countTaskString = String.valueOf(countTask);

                if(countTaskString.length()==1){
                    countTaskString = '00'+countTaskString;
                } else if(countTaskString.length()==2){
                    countTaskString = '0'+countTaskString;
                }

                String codiceImpianto = mappingNomeImpianto.get(tObj.WhatId);
                //(MKT-001.001)
                String numeroImpiantoCritico = codiceImpianto+'.'+countTaskString;

                Task taskToUpdate = new Task(   Id                          = tObj.Id,
                                                Z_NumeroImpiantoFiglio__c   = numeroImpiantoCritico);

                if(tObj.Subject==Cost.subjectImpFiglio){
                    taskToUpdateList.add(taskToUpdate);
                }
                addImpianto+=1;

                Z_ImpCritico__c impiantoCritico =  new Z_ImpCritico__c( Id                              = tObj.WhatId,
                                                                        Z_SommaTaskImpiantiCritici__c   = countTaskString);
                impiantiSet.add(impiantoCritico);
            }
        }

        System.debug('taskToUpdate ' + taskToUpdateList);

        if(!taskToUpdateList.isEmpty()){

            update taskToUpdateList;
            update new List<Z_ImpCritico__c>(impiantiSet);
        }

        System.debug('##############END TriggerTask##############');

    }

    /*
    *	Autore:			Andrea Borsani
    *	Data creazione:	09/07/2012
    *	Descrizione:	imposta il destinatario della mail MhPro.
    *					Il trigger viene eseguito solo quando si preme il pulsante
    */
    public static void Task_BI_MailMhPro(List<Task> listTask, Map<Id, Task> mapOld){

        if(VariabiliStatiche.runMailMHPro){

            List<Id> listIdTkt = new List<Id>();

            //Determino i ticket
            for(Task t: listTask)
                listIdTkt.add(t.WhatId);

            //Recupero l'email del tkt a cui è stata inoltrata
            Map<Id,Case> mapTkt = new Map<Id,Case>([select  id, Z_Email_UteFin_2__c, Z_Account_Email__c
                                                    from    Case
                                                    where   id in :listIdTkt]);

            Case tkt;
            for(Task t: listTask){

                tkt = mapTkt.get(t.WhatId);
                if(tkt!=null)
                    t.Description = 'Mail inviata a '+
                            (tkt.Z_Email_UteFin_2__c!=null? tkt.Z_Email_UteFin_2__c : tkt.Z_Account_Email__c );

            }

        } //if(VariabiliStatiche.runMailMHPro)

    }
}