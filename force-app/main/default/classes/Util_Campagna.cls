/**
*	Autore:			Andrea Borsani
*	Data creazione:	10/10/2017
*	Descrizione:	Contiene variabili/metodi d'utilità relativi alle campagne
*
**/
public class Util_Campagna {
    
    public static PrivacyData retrievePrivacyData(Campaign__c campCS){
    	
    	PrivacyData pd = new PrivacyData();
    	
    	// Creo il nome delle campagne secondo la convenzione [name] - [year]
	    String year 			= String.valueOf(Date.today().year());
	    String campagnaEmail 	= campCS.NomeEmail__c + ' - ' + year;
	    String campagnaCartaceo = campCS.NomeCartaceo__c + ' - ' + year;
	    
	    Id mailCamp;
	    Id cartCamp;
	    String msg=null;
	    
	    //Recupero gli id di delle campagne email e cartaceo
	    List<Campaign> listCampEmail = [select id
	    								from Campaign
	    								where name =:campagnaEmail limit 1];
	    								
	    List<Campaign> listCampCartaceo = [select id
	    									from Campaign
	    									where name =:campagnaCartaceo limit 1];
	    
	    if(listCampEmail.isEmpty())
	        msg = 'La campagna email denominata ['+campagnaEmail+'] non esiste';
	    else
	        mailCamp = listCampEmail.get(0).id;
	        
	    if(listCampCartaceo.isEmpty())
	        msg = (msg==null)?'La campagna cartacea denominata ['+campagnaCartaceo+'] non esiste': 
	                           msg+'\n\nLa campagna cartacea denominata ['+campagnaCartaceo+'] non esiste';
	    else
	        cartCamp = listCampCartaceo.get(0).id;
    	
    	pd.msg = msg;
    	pd.mailCamp = mailCamp;
    	pd.cartCamp = cartCamp;
    	
    	return pd;
    }
    
    public static void sendEmailErrorPrivacy(Campaign__c campCS, String msg){
    	
    	String year 			= String.valueOf(Date.today().year());
    	
		User userAlert = [select Id, Email
	        					from User
	        					where id = :campCS.idUserAlertMail__c];
	        					
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        //mail.setToAddresses(new String[]{userAlert.email});
        mail.setTargetObjectId(userAlert.Id);
        mail.setSenderDisplayName(UserInfo.getName());
        mail.setSubject('Campagna email e/o cartacea NON esistenti per l\'anno '+year);
        mail.setPlainTextBody(msg);
        
        mail.setUseSignature(false);
        mail.setSaveAsActivity(false);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
    }
    
    public static boolean isEmailPaperCamp(String val){
    	
    	return (String.isBlank(val) || val == Cost.EMAIL_DEFAULT);
    }
    
    public class PrivacyData{
    	
    	public String msg;
    	public Id mailCamp;
    	public Id cartCamp;
    }
}