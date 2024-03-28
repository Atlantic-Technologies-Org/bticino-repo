/*
    Creato da: Roberto
    Data Creazione: 06/10/2010
    
    Controlla che non si stia cancellando un nominativo principale
    e che non sia l'unico nominativo legato al cliente
*/
trigger Contact_BD_No_Principale_Unico_Nom on Contact (before delete) {

    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;

    if (!WFCAFGUtilities.stop)
    {
 
        Contact oldC = new Contact();
        oldC = Trigger.old[0];
        
        system.debug('***********Flag Principale: ' + oldC.Z_Nominativo_Principale__c);
       // Se il nominativo ha il flag di principale non si può cancellare
       if (oldC.Z_Nominativo_Principale__c)
         {
             oldC.addError('Non è possibile eliminare il nominativo principale');
         }
   }
}