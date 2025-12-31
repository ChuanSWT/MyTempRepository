#include <stdio.h>
#include <cuda_runtime.h>

__global__ void print_num()
{
    int tid = blockIdx.x * blockDim.x + threadIdx.x;   // 全局唯一线程 ID（1D）
    printf("%d\n",tid);
    
}
void solve_print_num(){
    print_num<<<2, 4>>>();
}
__global__ void vector_plus(int *nums1,int* nums2,int *ans,int n)
{
    int tid = blockIdx.x * blockDim.x + threadIdx.x;   // 全局唯一线程 ID（1D）
    if(tid>=n)
        return;
    ans[tid]=nums1[tid]+nums2[tid];
}
void solve_vector_plus(){
    int n=50;
    int *nums1,*nums2,*ans;
    cudaMallocManaged(&nums1,n*sizeof(int));
    cudaMallocManaged(&nums2,n*sizeof(int));
    cudaMallocManaged(&ans,n*sizeof(int));
    for(int i=0;i<n;++i){
        nums1[i]=i;
        nums2[i]=2*i;
    }
    vector_plus<<<4,32>>>(nums1,nums2,ans,n);
    cudaDeviceSynchronize();
    for(int i=0;i<n;++i){
        printf("%d ",ans[i]);
    }
    
    printf("\n");
}
__global__ void vector_multi(int *nums,int n)
{
    int tid = blockIdx.x * blockDim.x + threadIdx.x;   // 全局唯一线程 ID（1D）
    if(tid>=n)
        return;
    nums[tid]=nums[tid]*nums[tid];
}
void solve_vector_multi(){
    
    int n=100000000;
    int *nums;
    cudaMallocManaged(&nums,n*sizeof(int));
    for(int i=0;i<n;++i){
        nums[i]=i;
    }

    cudaEvent_t start, stop;            //创建事件
    cudaEventCreate(&start);
    cudaEventCreate(&stop);

    cudaEventRecord(start);             //开始测量时间               
    vector_multi<<<1000000,256>>>(nums,n);
    cudaEventRecord(stop);              //终止测量时间
    cudaEventSynchronize(stop);   
    cudaDeviceSynchronize();

    /*for(int i=0;i<n;++i){
        printf("%d ",nums[i]);
    }
    
    printf("\n");*/
    float ms = 0;
    cudaEventElapsedTime(&ms, start, stop);

    printf("Kernel time: %.3f ms\n", ms);

    cudaEventDestroy(start);
    cudaEventDestroy(stop);
}
int main()
{
    //solve_print_num();
    //solve_vector_plus();
    solve_vector_multi();
    return 0;
}
