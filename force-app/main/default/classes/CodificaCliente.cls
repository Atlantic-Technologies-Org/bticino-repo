public class CodificaCliente 
{
/*
 *   getCodiceCliente è il metodo che calcola un nuovo codice cliente aggiornando poi la tabella Z_Codice_Oggetto__c.
 *   L'algoritmo rileva il valore presente in Z_Codice_Oggetto__c relativamente ai clienti ed aggiunge 1. Il valore così
 *   ottenuto è ritornato e aggiornato in Z_Codice_Oggetto__c
 *
 *   @return String: un nuovo codice cliente
 */
    public static String getCodiceCliente()
    {
        // Esecuzione della query in Z_Codice_Oggetto__c per ottenere l'ultimo valore utilizzato
        Z_Codice_Oggetto__c co = [select Z_Ultimo_Utilizzato__c from Z_Codice_Oggetto__c where Z_Oggetto__c = :Cost.OGGETTO_CLIENTE for update][0];
        Integer ultimo = co.Z_Ultimo_Utilizzato__c.intValue();

        // Aumento di uno il valore 
        ultimo++;

        // Aggiorno l'ultimo valore utilizzato in Z_Codice_Oggetto__c
        co.Z_Ultimo_Utilizzato__c = ultimo;
        update co;

        return String.valueOf(ultimo);
    }

/*
 *   getCodiceSede è il metodo che calcola un nuovo codice sede a partire dall'ID del cliente indicato come riferimento per la codifica.
 *   L'algoritmo usa l'ID passato per selezionare la sede principale (che potrebbe non essere il cliente indicato) e ...
 *   ... successivamente aumenta il valore di Z_Numero_Sedi__c di 1 usandolo per comporre il codice sede ritornato
 *
 *   @param ID rifCod: l'ID Salesforce del cliente indicato come riferimento codicfica
 *   @return String: un nuovo codice sede (del tipo '1234-002')
 */
    public static String getCodiceSede(ID rifCod)
    {
        Account rif = [select Z_IDCliente__c from Account where Id = :rifCod][0];
		
		
        String root = rif.Z_IDCliente__c.split('-')[0];
        String likeString = root + '-%';       
        
        system.debug('BOBH2O CLIENTE RIFERIMENTO='+likeString);
        
        Account[] accs = [select Z_Numero_Sedi__c from Account where Z_IDCliente__c like :likeString AND Z_Sede_Principale__c = true for update];
        if (accs.size() == 1)
        {
            // Modifica AFranzini 04.05.2011 - calcolo progressivo di sede
            List<Account> listAcc = [select Id, Z_IDCliente__c from Account where Z_IDCliente__c like :likeString order by Z_IDCliente__c DESC];
            Account acc = listAcc[0];
            String maxSede = acc.Z_IDCliente__c.split('-')[1];
            Integer sedi = integer.valueOf(maxSede);
            
            // Com'era prima:
            //Account acc = accs[0];
            //Integer sedi = acc.Z_Numero_Sedi__c.intValue();
            
            sedi++;
            acc.Z_Numero_Sedi__c = sedi;

            // Ferma, tra gli altri, il trigger sul CAP che darebbe errore visto che acc non ha il CAP
            WFCAFGUtilities.stop = true;
			
			// Roberto 04/05/2015: Commentate le istruzioni perchè trasformano in GG il cliente scelto per la clonazione.
			//acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        	//acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
			
            update acc;

            return root + '-' + StringUtilities.Pad(String.valueof(sedi),'0',3,true);
        }
        else
            throw new WrongArgumentException('Il riferimento codifica indicato non corrisponde a nessun cliente presente in anagrafica oppure è presente più di una sede principale con lo stesso codice');
    }
}