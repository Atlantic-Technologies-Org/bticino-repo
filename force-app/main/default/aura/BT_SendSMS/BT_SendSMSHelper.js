({
	errorHandler:function(component,errors){    
        if(errors){
            if(errors[0] && errors[0].message)// To show other type of exceptions
                component.set("v.errorMessage", errors[0].message);
            if(errors[0] && errors[0].pageErrors) // To show DML exceptions
                component.set("v.errorMessage", errors[0].pageErrors[0].message); 
        }
        else
            component.set("v.errorMessage","Unknown error");
    }
})