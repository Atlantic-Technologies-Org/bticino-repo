public class CodiceServizi
{

    public static String getCodiceServizi(){
        return null;
    }
    
    //02/11/2011:ABorsani: creato metodo che restituisce il CS per gli account che hanno una macrocategoria
    //					   diversa da CAT,AGE
    public static Decimal getCodiceServiziStandard(){
    	
    	Codice_Servizi__c custSet = Codice_Servizi__c.getInstance('CS');
    	Decimal cs =(Decimal)( Math.random() * (custSet.Z_UpperBound_CSstd__c - custSet.Z_LowerBound_CSstd__c +1)
    					+custSet.Z_LowerBound_CSstd__c
    				 );
    	system.debug('$$$ codServ '+cs);
    	if(cs.scale()>0)
    		cs = cs.setScale(0);		 
    	return cs;
    }
    
     //02/11/2011:ABorsani: creato metodo che restituisce il CS per gli account che hanno una macrocategoria
    //					   uguale a CAT,AGE
    public static Decimal getCodiceServiziCAT_new(){
    	
    	Codice_Servizi__c custSet = Codice_Servizi__c.getInstance('CS');
    	Decimal cs = (Decimal)(  Math.random() * (custSet.Z_UpperBound_CScat__c -custSet.Z_LowerBound_CScat__c +1)
    					+custSet.Z_LowerBound_CScat__c
    				 );
    	system.debug('$$$ codServ '+cs);
    	if(cs.scale()>0)
    		cs = cs.setScale(0);
    	return cs;    	
    }
    
	//02/11/2011:ABorsani: metodo che salva sull'account il codice servizi
    public static void setCodServToAccount(Account acc, boolean isCATAGE){
    	
    	 try{
    	 		//Verifica macrocategoria per stabilire il tipo di codice servizi
    	 		acc.Z_Codice_servizi__c = (isCATAGE? getCodiceServiziCAT_new()+'00':''+getCodiceServiziStandard());
    	 		
            	update acc;
    	 		
            	//Recupero l'elenco dei contatti
            	List<Contact> listCon = [select id, Z_Codice_Servizi_Contatto__c 
		        						 from Contact
		        						 where accountid= :acc.Id
		        						 for update];
		        
		        //A seconda della macrocategoria, sui contatti viene impostato il codice servizi
		        if(!isCATAGE)		        						 
		        	for(Contact c: listCon)
		        		c.Z_Codice_Servizi_Contatto__c = acc.Z_Codice_Servizi__c;
		        else{
		        	integer index = 1;
		        	for(Contact c: listCon){
		        		c.Z_Codice_Servizi_Contatto__c = ''+(Decimal.valueOf(acc.Z_Codice_Servizi__c)+ index);
		        		index++;
		        	}	
		        }
		        
		        //Aggiornamento del codice servizi sui contatti
		        if(!listCon.isEmpty()){
		        	VariabiliStatiche.runCodiceServizi = true;
			        update listCon;
			        VariabiliStatiche.runCodiceServizi = false;
		        } //if(!listCon.isEmpty()){
            	
            }catch(Exception e){
            	
            	//In caso di valore duplicato, si ritenta con la generazione
                if (e.getMessage().contains('DUPLICATE_VALUE')){
                	
	               system.debug('$$$ codServ doppio: ' + acc.Z_Codice_servizi__c);
	               setCodServToAccount(acc, isCATAGE);
	            }
	            else
	            	throw e;
            }          
    }
    
    //02/11/2011:ABorsani: metodo che verifica la macrocategoria sull'account
    public static void checkCodiceServiziByMacrocategoria(Account accNew, Account accOld){
    	
    	//03/11/2011:ABorsani: Verifica macrocategoria
		if(accNew.Z_MacroCat__c != accOld.Z_MacroCat__c){
			
			//12/01/2016 - Rotatori - Cambiato Z_Macrocategoria__c con Z_MacroCat__c 
			if(accOld.Z_MacroCat__c==null){ //Condizione per inserimento account //12/01/2016 - Rotatori - Cambiato Z_Macrocategoria__c con Z_MacroCat__c 
				system.debug('$$$ inserimento acc');
				if(accNew.Z_MacroCat__c!= Cost.MACROCAT_CAT && accNew.Z_MacroCat__c!= Cost.MACROCAT_AGE)	
					setCodServToAccount(accNew, false);
				else
					if(accNew.Z_MacroCat__c== Cost.MACROCAT_CAT || accNew.Z_MacroCat__c!= Cost.MACROCAT_AGE)	 
						setCodServToAccount(accNew, true);
			}
			else{	//Condizione per aggiornamento account
				system.debug('$$$ update acc');
				//12/01/2016 - Rotatori - Cambiato Z_Macrocategoria__c con Z_MacroCat__c 
				if(accNew.Z_MacroCat__c!= Cost.MACROCAT_CAT && accNew.Z_MacroCat__c!= Cost.MACROCAT_AGE &&
			   	   (accOld.Z_MacroCat__c == Cost.MACROCAT_CAT || accOld.Z_MacroCat__c == Cost.MACROCAT_AGE)
			    )
				   	setCodServToAccount(accNew, false);
				else
					if((accNew.Z_MacroCat__c== Cost.MACROCAT_CAT || accNew.Z_MacroCat__c== Cost.MACROCAT_AGE) &&
			   	       accOld.Z_MacroCat__c != Cost.MACROCAT_CAT && accOld.Z_MacroCat__c != Cost.MACROCAT_AGE
			          )
			          	setCodServToAccount(accNew, true); 	
			}		
		} //if(accNew.Z_Macrocategoria__c != accOld.Z_Macrocategoria__c)	
    } //End checkCodiceServiziByMacrocategoria
    
    //02/11/2011:ABorsani: metodo che determina il codice servizi da assegnare al contatto
    //					   senza salvare sul db il contatto
    public static void checkCSContatto(Account accNew, Account accOld,Contact con){
    	
    	if(accOld!=null){
	    	if(accNew.Z_Macrocategoria__c!= Cost.MACROCAT_CAT && accNew.Z_Macrocategoria__c!= Cost.MACROCAT_AGE &&
		   	   (accOld.Z_Macrocategoria__c == Cost.MACROCAT_CAT || accOld.Z_Macrocategoria__c == Cost.MACROCAT_AGE)
		    )
			   	con.Z_Codice_Servizi_Contatto__c =  accNew.Z_Codice_Servizi__c; 
			else
				if((accNew.Z_Macrocategoria__c== Cost.MACROCAT_CAT || accNew.Z_Macrocategoria__c== Cost.MACROCAT_AGE) &&
		   	       accOld.Z_Macrocategoria__c != Cost.MACROCAT_CAT && accOld.Z_Macrocategoria__c != Cost.MACROCAT_AGE
		          ){
					List<AggregateResult> listAgg= [select max(Z_Codice_Servizi_Contatto__c) codServ
					    							from Contact
					    							where accountId = :accNew.Id];
					system.debug('$$$ max codServ '+listAgg[0].get('codServ'));    							
					con.Z_Codice_Servizi_Contatto__c = ''+(Integer.valueOf(listAgg[0].get('codServ')!=null? listAgg[0].get('codServ'): accNew.Z_Codice_Servizi__c)+1);
		          }
		        else
		        	//La macrocategoria dell'account destinazione coincide con quella dell'account di origine
		        	if(accNew.Z_Macrocategoria__c!= Cost.MACROCAT_CAT && accNew.Z_Macrocategoria__c!= Cost.MACROCAT_AGE &&   //Caso !=CAT,AGE
		   	   		   accOld.Z_Macrocategoria__c != Cost.MACROCAT_CAT && accOld.Z_Macrocategoria__c != Cost.MACROCAT_AGE)
		    		  {
		    		  		system.debug('$$$ stessa macroategoria !=CAT,AGE');
		    		  		con.Z_Codice_Servizi_Contatto__c =  accNew.Z_Codice_Servizi__c;
		    		  }
		    		else
		    			if((accNew.Z_Macrocategoria__c== Cost.MACROCAT_CAT || accNew.Z_Macrocategoria__c== Cost.MACROCAT_AGE) &&  //Caso ==CAT,AGE
		    			   (accOld.Z_Macrocategoria__c== Cost.MACROCAT_CAT || accOld.Z_Macrocategoria__c== Cost.MACROCAT_AGE)
		    			  ){
		    			  	 //Non accade nulla
		    			  	 system.debug('$$$ stessa macroategoria CAT,AGE');
		    			  	  List<AggregateResult> listAgg= [select max(Z_Codice_Servizi_Contatto__c) codServ
						    							from Contact
						    							where accountId = :accNew.Id];
							  system.debug('$$$ max codServ '+listAgg[0].get('codServ'));    							
							  con.Z_Codice_Servizi_Contatto__c = ''+(Integer.valueOf(listAgg[0].get('codServ')!=null? listAgg[0].get('codServ'): accNew.Z_Codice_Servizi__c)+1);
		    			  }
    	}
    	else{
    		system.debug('$$$ inserimento contatto  VariabiliStatiche.selMacroCatAcc '+VariabiliStatiche.selMacroCatAcc);
    		if(VariabiliStatiche.selMacroCatAcc!=null){	//Creazione contatto da pagina VF creazione cliente
    			if(!VariabiliStatiche.selMacroCatAcc.startsWith(Cost.Macrocat_CAT) && 
    		     !VariabiliStatiche.selMacroCatAcc.startsWith(Cost.Macrocat_AGE)){
    		     	system.debug('$$$ NON CAT-AGE');
    		     	con.Z_Codice_Servizi_Contatto__c =  accNew.Z_Codice_Servizi__c;
    		     }
    		    else
    		    	{
	    		    List<AggregateResult> listAgg= [select max(Z_Codice_Servizi_Contatto__c) codServ
						    							from Contact
						    							where accountId = :accNew.Id];
						system.debug('$$$ max codServ '+listAgg[0].get('codServ'));    							
						con.Z_Codice_Servizi_Contatto__c = ''+(Integer.valueOf(listAgg[0].get('codServ')!=null? listAgg[0].get('codServ'): accNew.Z_Codice_Servizi__c)+1);
    		    	}
    		} //Creazione contatto da interfaccia SF
    		else
    		if(checkMacroCatNewNOCatAge(accNew)){
    		     	system.debug('$$$ NON CAT-AGE');
    			con.Z_Codice_Servizi_Contatto__c =  accNew.Z_Codice_Servizi__c;
    		    }
    		else
    			if(accNew.Z_Macrocategoria__c== Cost.MACROCAT_CAT || accNew.Z_Macrocategoria__c== Cost.MACROCAT_AGE){
    				List<AggregateResult> listAgg= [select max(Z_Codice_Servizi_Contatto__c) codServ
					    							from Contact
					    							where accountId = :accNew.Id];
					system.debug('$$$ max codServ '+listAgg[0].get('codServ'));    							
					con.Z_Codice_Servizi_Contatto__c = ''+(Integer.valueOf(listAgg[0].get('codServ')!=null? listAgg[0].get('codServ'): accNew.Z_Codice_Servizi__c)+1);
    				
    			}
    	}
    }
    
    //18/07/2018:ABorsani:aggiunto per aggiornamento flusso THR CRM-1073: nuova org vendita
    public static boolean checkMacroCatNewNOCatAge(Account accNew){
    	
    	return (accNew.Z_Macrocategoria__c	!=	Cost.MACROCAT_CAT &&
    			accNew.Z_Macrocategoria__c	!=	Cost.MACROCAT_AGE &&
    			accNew.Z_Partita_IVA__c		!=	Cost.Bticino_PIVA);
    }
    
    public static boolean checkMacroCatOldNOCatAge(Account acc){
    	
    	return (acc.Z_MacroCat__c	!=	Cost.MACROCAT_CAT &&
    			acc.Z_MacroCat__c	!=	Cost.MACROCAT_AGE &&
    			acc.Z_Partita_IVA__c!=	Cost.Bticino_PIVA);
    }
    //
}