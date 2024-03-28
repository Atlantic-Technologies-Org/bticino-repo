/*
*	Autore:					Andrea Borsani
*	Data creazione:			25/10/2011
*	Modifica:				-
*	Descrizione:			Mostra i movimenti degli articoli a conto deposito del CAT
*							invocando un web service apposito
*
*/
public class DisplayMovimenti {

	List<WS_MagazziniService.movimenti> listMovWS				{get; set;}
	public List<custMovimento> listMov								{get; set;}
	transient Map<String,String> mapParams;
	public boolean 	error											{get; set;}
	public String	prodCode										{get; set;}
	public String	catName											{get; set;}
	public Boolean  isTest 											{get; set;}
	public String   errCode  										{get; set;}
	
	public DisplayMovimenti(){
		
		
		//Invocazione del web service
		try{
			
			mapParams 		=	ApexPages.currentPage().getParameters();
			
			String catId 	=	mapParams.get('param');
			String codArt 	=	mapParams.get('art');
			
			isTest 			= 	mapParams.get('isTest')!=null ? Boolean.valueOf(mapParams.get('isTest')):false;
			errCode 		=	mapParams.get('errCode');
			
			//system.debug('$$$ param '+catId+' - art '+codArt);
			
			//Verifico che il cat possa vedere gli articoli in proprio possesso
			User catUser = [SELECT Id, AccountId FROM User WHERE Id =:UserInfo.getUserId()];
			Account cat;
			if(catUser.AccountId!=null)
				cat = [select id from Account where id= :catUser.AccountId];
				
			//system.debug('$$$ catUser.AccountId '+ catUser.AccountId+ ' - cat '+cat+
			//' - cat.Id '+cat.Id+ ' - UserInfo.getProfileId() '+ UserInfo.getProfileId()+ ' - catId '+ catId);
			
			if(catUser.AccountId!=null && cat!=null && cat.Id!=catId && 
				UserInfo.getProfileId()!=Cost.PROFILE_ADMIN){ //il CAT tenta di vedere le movimentazioni di altri CAT
				SystemMessage.messageError('Nessun movimento esistente per l\'articolo');
				error = true;
			}
			else{
				//Verifico che l'articolo esista sul conto deposito
				List<Z_ContoDeposito__c> listCD = [Select id, Z_Cat__r.Name, Z_Cat__r.Z_ContoDeposito__c, Z_Prodotto__r.ProductCode
							                From Z_ContoDeposito__c 
							                Where z_Cat__c = :catId and Z_Prodotto__c=:codArt];
				
				if(!listCD.isEmpty()){
					system.debug('$$$ listCD[0].Z_Cat__r.Z_ContoDeposito__c '+ listCD[0].Z_Cat__r.Z_ContoDeposito__c);
					catName = listCD[0].Z_Cat__r.Name;
					prodCode = listCD[0].Z_Prodotto__r.ProductCode;
					WS_MagazziniService.MagazziniPort mp = new WS_MagazziniService.MagazziniPort();
					mp.timeout_x = 120000;
					//listMov = t.getMovimenti(1, 1,'5001');
					
					//RPEPE mofifica 24-01-2012 per coprire il test
					if (!isTest)
       					 listMovWS = mp.getMovimenti(7, integer.valueOf(listCD[0].Z_Cat__r.Z_ContoDeposito__c), prodCode);//'BT-2131');
      				else{

           				listMovWS = new List<WS_MagazziniService.movimenti>();

			            //Creo un movimento valorizzando il campo codice errore con errCode
			            WS_MagazziniService.movimenti  mov = new WS_MagazziniService.movimenti();
			            mov.codiceErrore = Integer.valueOf(errCode);

            			//Aggiungo il movimento alla lista
            			listMovWS.add(mov);
						}
					
					//listMovWS = mp.getMovimenti(7, integer.valueOf(listCD[0].Z_Cat__r.Z_ContoDeposito__c), prodCode);//'BT-2131');
					
					if(listMovWS[0].codiceErrore==0){
						error = false;
						listMov = new List<custMovimento>();
						
						for(WS_MagazziniService.movimenti mov: listMovWS)
							listMov.add(new custMovimento(mov));
						listMovWS.clear();
					}					
					else if(listMovWS[0].codiceErrore==1){
						SystemMessage.messageWarning('Nessun movimento esistente per articolo ['+listCD[0].Z_Prodotto__r.ProductCode+'] e CAT ['+catName+']');
						error = true;
					}
					else if (listMovWS[0].codiceErrore==2){
						SystemMessage.messageError('Si è verificato un errore durante la richiesta: riprovare e qualora perista contattare l\'amministratore del sistema');
						error = true;
					}
					else if (listMovWS[0].codiceErrore==3){
						SystemMessage.messageInfo('Causa numero di movimentazioni elevate, sono mostrati solo gli ultimi 200 movimenti');
						error = false;
						
						listMov = new List<custMovimento>();
						
						for(WS_MagazziniService.movimenti mov: listMovWS)
							listMov.add(new custMovimento(mov));
						listMovWS.clear();
					}
					system.debug('$$$ listMovWS '+listMovWS);
				} //if(!listCD.isEmpty())
				else{
					
					SystemMessage.messageWarning('Nessun movimento esistente per l\'articolo');
					error= true;
				}
			} //if(catUser.AccountId!=null
		}catch(Exception e){
			system.debug('$$$ '+e);
			SystemMessage.messageError(''+e);
			error = true;
		}
	}
	
	public class custMovimento{
		
		public WS_MagazziniService.movimenti mov	{get; set;}
		public String	dateFormatted	{get{ return (mov.dataMovimento!=null? 
													''+mov.dataMovimento.format('dd-MM-yyyy'):'');}
										}
		
		public String sQta	{ get{ return (mov.Quantita!=null? ''+mov.Quantita.format() :'0');}}
		
		public custMovimento(WS_MagazziniService.movimenti mov){
			this.mov = mov;
		}
	}
}