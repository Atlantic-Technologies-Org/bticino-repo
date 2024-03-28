/*
*	Autore:         Andrea Borsani
*	Data creazione: 25/11/2019
*	Descrizione:    contiene le logiche relative all'oggetto task
*   Classi di test: TestClassTask, Test_CallCenter_NoData
*
**/
trigger Task on Task (before insert, before update, before delete, after insert, after update, after delete, after undelete) {

    if(trigger.isBefore){

        if(trigger.isInsert){

            TaskHandler.Task_BI_MailMhPro(Trigger.new, Trigger.oldMap);
        }

    }else{ //isAfter

        if(trigger.isInsert){

            TaskHandler.Task_AI_SendMailImportFatt(Trigger.new, Trigger.oldMap);

            TaskHandler.CreaImpiantoFiglio(Trigger.new, Trigger.oldMap);
        }

    }

}