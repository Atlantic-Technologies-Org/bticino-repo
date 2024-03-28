Global Class bicFutureClass 
{ 
    // 
    //    Aggiorna lo stato del cliente a NON ATTIVO quando questo non ha NOMINATIVI
    //
    @future
    
    Public Static void AccountUpdate( id acc )
    {
        system.debug('H2O - @future AccountUpdate ' + acc );
        Account accNotActive;
        accNotActive = new Account(id=acc,Z_Stato_cliente__c = cost.cliNonAttivo);
        update accNotActive;
        system.debug('H2O - @future  AccountUpdate ' + acc );        
    }
    
   /* //
    // DISATTIVA i NOMINATIVI QUANDO VIENE DISATTIVATO IL CLIENTE
    
    Public Static void ContactUpdate( id acc )
    {
        system.debug('H2O - @future ACCOUNT' + acc );
        String nomRecType = [ Select Id from RecordType where Name = :Cost.anagNominativoNonAttivo limit 1 ].Id;
        system.debug('H2O - @future RECORD TYPE '+ nomRecType );
        List<Contact> lnom = [Select Id, RecordTypeId, Z_Stato_Nominativo__c, OwnerId from Contact where AccountId = :acc];    
        
        for(Contact c : lnom ) {            
            c.RecordTypeId = nomRecType;
            c.Z_Stato_Nominativo__c = 'Non Attivo';  
            c.Z_Titolare_Non_Attivo__c = [ Select Id, Name from User where Id = :c.OwnerId limit 1 ].Name;          
        }
        update lnom;
    }*/
    
}