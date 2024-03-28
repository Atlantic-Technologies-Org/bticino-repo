public class MDCSetOrder
{
/*   Autore: Roberto
 *   Data: 04/07/2014
 *   getMMSMOrder è il metodo che calcola il valore da attribuire al campo utilizzato per il sort nella visualizzazione di
 *    microsegnalazione e Segnalazioni di mercato lato tablet.
 *   L'algoritmo rileva il valore presente in Z_Codice_Oggetto__c relativamente all'oggetto che viene passato
 *   e lo decrementa di 1.
 *
 *   @return String: un nuovo codice cliente
 */
    public static String getMMSMOrder(boolean flag_mm )
    {
        Integer ultimo;
        String objName;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        Utility__c ut = Utility__c.getInstance();
        
        // Esecuzione della query in Z_Codice_Oggetto__c per ottenere l'ultimo valore utilizzato
        if ( flag_mm ) {
            // Calcolo order Microsegnalazione
            objName = ut.Z_MDC_MM_OrOb__c;
            co = [select Z_Ultimo_Utilizzato__c from Z_Codice_Oggetto__c where Z_Oggetto__c = :ut.Z_MDC_MM_OrOb__c for update][0];
            ultimo = co.Z_Ultimo_Utilizzato__c.intValue();
        }else
        {
            // Calcolo order Segnalazione di Mercato        
            objName = ut.Z_MDC_SM_OrOb__c;
            co = [select Z_Ultimo_Utilizzato__c from Z_Codice_Oggetto__c where Z_Oggetto__c = :ut.Z_MDC_SM_OrOb__c for update][0];
            ultimo = co.Z_Ultimo_Utilizzato__c.intValue();
        }
        // Diminuisco il valore 
        ultimo--;

        // Aggiorno l'ultimo valore utilizzato in Z_Codice_Oggetto__c
        co.Z_Ultimo_Utilizzato__c = ultimo;
        update co;

        return String.valueOf(ultimo);
    }   
}