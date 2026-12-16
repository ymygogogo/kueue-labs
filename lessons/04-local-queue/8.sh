kubectl label ns tenant-b labs.kueue.dev/tenant=tenant-b --overwrite
lab check 8
lab trace train-b-02 -n tenant-b
lab jobs
