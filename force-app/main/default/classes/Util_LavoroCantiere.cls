/**
*   Autore:         Roberto Dell'Acqua
*   Data creazione: 23/08/2016
*   Descrizione:    Contiene costanti e metodo di utilità del Cantiere/Lavoro
*   Modifica:                       
**/
public class Util_LavoroCantiere {

    public static String TIPO_OPPORTUNITA_CANTIERE      = 'CANTIERE';
    public static String TIPO_OPPORTUNITA_LAVORO        = 'LAVORO'; 
    public static String TIPO_OPPORTUNITA_GRANDELAVORO  = 'GRANDE LAVORO';
    public static String TIPO_OPPORTUNITA_SEGNALAZIONE  = 'SEGNALAZIONE';
    public static String STATO_OPPORTUNITA_APERTA = 'APERTA';
    public static Boolean isDeclassifica = false;
    
    public static boolean Block = false;
    
    public static boolean CheckTeamAzione (id idPrg, Id idUtente) {
         // Se non appartiene al Team Azione
         List<Z_Team_Azione__c> lta = [Select Z_Progetto__c, Z_Ruolo_Venditore__c, Z_Utente__c 
                                         from Z_Team_Azione__c 
                                        where Z_Progetto__c = :idPrg
                                          and Z_Utente__c = :idUtente];
                                          
         // Se la lista non è vuota, l'utente appartiene al TA                              
         return !lta.IsEmpty();
    }

}