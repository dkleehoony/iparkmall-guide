module.exports = {
  apps: [
    {
      name: 'iparkmall-guide',
      script: 'npx',
      args: 'wrangler pages dev dist --d1=iparkmall-production --local --ip 0.0.0.0 --port 3000',
      env: {
        NODE_ENV: 'development',
        PORT: 3000
      },
      watch: false,
      instances: 1,
      exec_mode: 'fork'
    }
  ]
}
