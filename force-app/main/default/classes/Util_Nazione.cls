/**
*	Autore:			Andrea Borsani
*	Data creazione: 22/11/2016
*	Descrizione:	Contiene variabili/metodi di utilità delle nazioni
*
*	Coperta da metodo Test_RichiestaPrevNew.embargoNazione
*
**/
public class Util_Nazione {

    public static String embargototaleMsg = 'Nazione sottoposta ad embargo totale: '+
    										'non è possibile proseguire con l\'operazione';

    public static String missingNaz = 'Nazione sconosciuta';

    public static String embargoParzMsg = 'Divieto ad operare nei settori militare, difesa e nucleare. '+
											'In caso di dubbio rivolgersi all\'ufficio legale.';

    //22/11/2016:ABorsani:aggiunto per embargo
    public static List<Z_Nazione__c> getNazioneByName(List<String> listNaz){

    	return [select id, Name, Z_EmbargoParziale__c, Z_EmbargoTotale__c
				from Z_Nazione__c
				where Name in :listNaz OR Z_Codice__c in :listNaz];
    }
    //

    //11/12/2018:ABorsani: aggiunto per GDPR - Parte I
    public static List<String> listCountryGdpr{

    	get{

    		if(listCountryGdpr==null){

    			listCountryGdpr = new List<String>();

    			List<Z_Nazione__c> listGdpr = [select id, Z_Codice__c
    											from Z_Nazione__c
    											where Z_EnableGdpr__c=true];

    			for(Z_Nazione__c naz: listGdpr){

    				listCountryGdpr.add(formatNazione(naz.Z_Codice__c));
    			}
    		}

    		return listCountryGdpr;
    	}

    	set;
    }

    public static String formatNazione(String value){

    	return (String.isNotBlank(value)? value.toUpperCase(): '');
    }
    //
}