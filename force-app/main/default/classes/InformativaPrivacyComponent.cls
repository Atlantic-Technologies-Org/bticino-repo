/**
*   Autore:         Andrea Borsani
*   Data creazione: 17/10/2017
*   Descrizione:    controllore componente omonimo, usato per generare il PDF
*                   o l'HTML dell'informativa sulla privacy
*
**/
public without sharing class InformativaPrivacyComponent{
    
    public String campId    {get; set;}
    public String contId    {get; set;}
    public String leaId     {get; set;}
    
    public String content{
        
        get{
            
            System.debug('$$$ campId '+campId+' - contId '+contId+' - leaId '+leaId);
            
            Blob contentVar;
            String contStr = '';
            
            if(campId!=null && (contId!=null || leaId!=null)){
                
                String urlToInvoke = '/apex/InformativaPrivacy?'+
                                                        CampaignPrivacyController.paramCamp+'='+campId+'&'+
                                                        CampaignPrivacyController.paramHTML+'=&'+
                                                        (contId!=null?  CampaignPrivacyController.paramContId+'='+contId+'&' : '')+
                                                        (leaId!=null?   CampaignPrivacyController.paramLeadId+'='+leaId : '');
                                                        
                system.debug('$$$ urlToInvoke '+urlToInvoke);
                PageReference pagina = new PageReference(urlToInvoke);
                
                if (!Test.isRunningTest()){
                	
                    contentVar = pagina.getContent(); // .getContent() must be skipped when running a test
                	system.debug('$$$ contentVar '+contentVar);
                }
                
                if (contentVar!=null){
                	
                    system.debug('$$$ convert to string');
                    contStr =contentVar.toString();
                }
            }
            
            return contStr;
        }
        
        set;
    }
    
    public InformativaPrivacyComponent(){}  
}