/**
*	Autore:			Andrea Borsani
*	Data creazione: 26/06/2014
*	Descrizione:	Classe contenenti metodi di utilità utilizzati per la parte di eCommerce
*	Classi di test:	Test_WebServices_New, TEST_ODS
*
**/
public class Util_eCommerce {

	// Metodo che recupera il Contatto del Soggetto presso cui intervenire nel caso sia stato selezionato 
    // il flag Z_Stesso_Indirizzo_Richiedente__c
    public static void getContatto(Z_OrdineServizio__c ods) {
    	
        if(ods.Z_Stesso_Indirizzo_Richiedente__c) {
        	
            List<Contact> lNom = [	Select	Name 
									From	Contact 
									Where	AccountId = :ods.Z_Cliente__c and 
											Z_Nominativo_Principale__c=true];
            if(!lNom.isEmpty()){
            	
            	Contact con	=	lNom[0];
            	
            	ods.Z_Contatto_Intervento__c	= con.Name;
            	
            	//28/01/2019:ABorsani:22013 - ODS gestiti da Primetec
            	ods.Z_Contatto__c				= con.Id;	
            	//
            }
        }
    }
    
    // Metodo che ritorna TRUE se esistono Contratti ancora ATTIVATI oppure 
    //Ordini di Servizio REGISTRATI o IN LAVORAZIONE per l'Impianto
    public static Boolean checkContrOdsForAssetWS(String idImp) {
    	
        List<Contract> lContr = [Select Id
        						From Contract 
        						Where Z_Impianto__c = :idImp and 
        								Status = 'Attivato'];
        								
        List<Z_OrdineServizio__c> lOds = [Select Id 
        								  From Z_OrdineServizio__c
        								  Where Z_Impianto__c = :idImp and 
        								  		Stato__c IN (:Cost.ODS_REGISTRATO, :Cost.ODS_INLAVORAZIONE)];
        								  
        return (lContr.isEmpty() && lOds.isEmpty());
    }
    
    //24/07/2019:ABorsani:aggiunto per 25863:Batch_eCommerce_AvvenutoPagamento: Read timed out
    public	static	final	String	NO_CONNESSIONE	= 'Impossibile connettersi all\'eCommerce';
	public	static	final	String	validRespCode	= '1';

/*Dario Buitta 2023-09-20 Pulizia


    public static String getECommerceSession(WS_eCommerce.Port port){

		String jSession;

		Utility__c utCS = Utility__c.getinstance();

		system.debug('### Util_eCommerce.jSession- URL: '+utCS.Z_eCommerce_EndPoint__c+
					'\n Z_eCommerce_User__c: ' + utCS.Z_eCommerce_User__c+
					'\n Z_eCommerce_Password__c: ' + utCS.Z_eCommerce_Password__c);

		jSession = port.login(utCS.Z_eCommerce_User__c, utCS.Z_eCommerce_Password__c);
		system.debug('##### jSession: ' + jSession);

		return jSession;
	}

	public static Map<String, String> inizializzaMappaErrore(){

		return new Map<String, String>{
										'0'	=>	'Unknown Error.',
										'1'	=>	'Internal Error. Please see log for details.',
										'2'	=>	'Access denied.',
										'3'	=>	'Invalid api path.',
										'4'	=>	'Resource path is not callable.',
										'5'	=>	'Session expired.'
									};
	}*/
	//

}