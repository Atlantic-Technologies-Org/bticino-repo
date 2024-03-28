/**
 * Test classes: Test_Account_New
 */
public class CalcolaNumeroSedi
{
    // Ricalcola il numero delle sedi ATTIVE e NON ATTIVE di un cliente sulla sede principale
    // e su quelle secondarie, senza considerare le sedi eventualmente CANCELLATE dall'amministratore
    public Static void getNumeroSedi(Account acc) {
        
        Integer numSedi = 0;
        Integer numSediDisattive = 0;        
        String likeString = acc.Z_IDCliente__c.split('-')[0] + '-%';
        
        // Calcolo le sedi ATTIVE
        //22/03/2023:ABorsani:added limit clause for BICSWT-1508 Anagrafica cliente: errore nella funzione CLONA SEDE
        List<Account> accCont = [SELECT Id, Z_Numero_Sedi__c,Z_IDCliente__c
                                FROM    Account
                                WHERE   Z_IDCliente__c like :likeString AND
                                        Z_Stato_Cliente__c = :Cost.cliAttivo
                                LIMIT 100];
        if(accCont.IsEmpty()) {
            numSedi = 0;
        }else {
            numSedi = accCont.Size();
        }
        
        // Calcolo le sedi NON ATTIVE    
        //List<Account> accDisattCont = [select Id, Z_Numero_Sedi__c,Z_IDCliente__c from Account where Z_IDCliente__c like :likeString AND Z_Stato_Cliente__c = :Cost.cliNonAttivo AND IsDeleted = false];
        //if(accDisattCont.IsEmpty())
        //    numSediDisattive = 0;
        //else
        //    numSediDisattive = accDisattCont.Size();    
            
        // Aggiorno tutte le SEDI ATTIVE compresa quella principale
        for (Account a : accCont)
        {
            a.Z_Numero_Sedi__c = numSedi;
            a.Z_Numero_sedi_Non_Attive__c = numSediDisattive;
        }        
        //update accCont;
        /*Database.Saveresult[] listSaveRes=database.update(accCont,false);
        for(Database.Saveresult srs: listSaveRes)
            if(!srs.isSuccess())
                ApexPages.addMessage(new Apexpages.Message(ApexPages.Severity.Warning,srs.getErrors().get(0).getMessage()));
        */
        // Aggiorno tutte le SEDI NON ATTIVE
        //for (Account aD : accDisattCont)
        //{
        //    aD.Z_Numero_Sedi__c = numSedi;
        //    aD.Z_Numero_sedi_Non_Attive__c = numSediDisattive;
        //}
        //update accDisattCont;
        /*listSaveRes=database.update(accDisattCont,false);
        for(Database.Saveresult srs: listSaveRes)
            if(!srs.isSuccess())
                ApexPages.addMessage(new Apexpages.Message(ApexPages.Severity.Warning,srs.getErrors().get(0).getMessage()));

        */
        //Creo un'unica lista
        List<Account> listAccUpd = new List<Account>();
        listAccUpd.addAll(accCont);
        // listAccUpd.addAll(accDisattCont);
        
        SavePoint sp =Database.setSavepoint();
        
        Database.Saveresult[] listSaveRes=database.update(listAccUpd,false);
        integer index =0;
        boolean isFirst = true;
        String error;
        for(Database.Saveresult srs: listSaveRes)
        {
           if(!srs.isSuccess())
           { //L'aggiornamento NON è andato a buon fine
            
                if(!isFirst)
                    error = ' - Il cliente ['+listAccUpd.get(index).Z_IDCliente__c+'] NON si può aggiornare per il seguente motivo: '+srs.getErrors().get(0).getMessage();
                else
                {
                    error = 'Il cliente ['+listAccUpd.get(index).Z_IDCliente__c+'] NON si può aggiornare per il seguente motivo: '+srs.getErrors().get(0).getMessage();
                    //Al primo errore ripristino lo stato del db
                    Database.rollback(sp);
                    isFirst = false;
                }
           } //if(!srs.isSuccess()) 
            
           index++;
        } //for(Database.Saveresult srs: listSaveRes)
        
        if(error!=null && error!='')
            acc.addError(error);
    }
}