FROM nginx:alpine
COPY build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/nginx.conf
EXPOSE 8080
USER 1001
ENTRYPOINT ["sh", "-c", "API_SERVICE_DNS=\"${API_SERVICE_DNS:-api.mangatsu.svc.cluster.local}\"; until nslookup \"$API_SERVICE_DNS\" >/dev/null 2>&1; do echo \"Waiting for API service DNS: $API_SERVICE_DNS\"; sleep 2; done; exec nginx -g 'daemon off;'"]
